import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../database/database.dart';
import '../encryption/document_vault_service.dart';
import 'backend_client.dart';
import 'backend_sync_credentials.dart';
import 'sync_dataset.dart';

class VaultSyncStatus {
  const VaultSyncStatus({
    required this.state,
    this.message,
    this.revision,
    this.syncedAt,
  });

  final String state;
  final String? message;
  final int? revision;
  final DateTime? syncedAt;
}

class VaultSyncService {
  VaultSyncService._();

  static const _tableOrder = <String>[
    'users',
    'profiles',
    'accounts',
    'cards',
    'transactions',
    'plans',
    'goals',
    'split_groups',
    'split_expenses',
    'documents',
    'subscriptions',
    'emis',
    'preferences_table',
    'valuation_snapshots',
    'notification_candidates',
    'investment_holdings',
    'investment_transactions',
  ];
  static const _collectionToTable = <String, String>{
    'users': 'users',
    'profiles': 'profiles',
    'accounts': 'accounts',
    'cards': 'cards',
    'transactions': 'transactions',
    'plans': 'plans',
    'goals': 'goals',
    'splitGroups': 'split_groups',
    'splitExpenses': 'split_expenses',
    'documents': 'documents',
    'subscriptions': 'subscriptions',
    'emis': 'emis',
    'preferences': 'preferences_table',
    'valuationSnapshots': 'valuation_snapshots',
    'notificationCandidates': 'notification_candidates',
    'investments': 'investment_holdings',
    'investmentTransactions': 'investment_transactions',
  };
  static const _booleanFields = {
    'isArchived',
    'privacyMode',
    'notificationsEnabled',
    'notifications',
    'isPriceHike',
    'isDuplicateCandidate',
    'hidden',
    'localPruned',
  };
  static final _cipher = AesGcm.with256bits();
  static bool _running = false;
  static bool get isRunning => _running;
  static final ValueNotifier<VaultSyncStatus> statusNotifier =
      ValueNotifier<VaultSyncStatus>(const VaultSyncStatus(state: 'idle'));

  static Future<void> recordTombstone(
    AppDatabase database, {
    required String profileId,
    required String collectionName,
    required String recordId,
  }) async {
    await database.customInsert(
      'INSERT OR REPLACE INTO "sync_tombstones" (id, profile_id, collection_name, record_id, deleted_at) VALUES (?, ?, ?, ?, ?)',
      variables: [
        Variable.withString('$collectionName:$recordId'),
        Variable.withString(profileId),
        Variable.withString(collectionName),
        Variable.withString(recordId),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ],
      updates: {database.syncTombstones},
    );
  }

  static Future<bool> synchronize({
    required AppDatabase database,
    required String databaseKey,
  }) async {
    if (_running) return false;
    var credentials = await BackendSyncCredentials.read();
    if (credentials == null) return false;
    _running = true;
    statusNotifier.value = VaultSyncStatus(
      state: 'syncing',
      revision: credentials.revision,
    );
    try {
      var baseline = credentials.baseline;
      var refreshedOnce = false;
      for (var attempt = 0; attempt < 4; attempt++) {
        final Response<Map<String, dynamic>> remoteResponse;
        try {
          remoteResponse =
              await FinGrowBackendClient.authenticated<Map<String, dynamic>>(
                credentials!.accessToken,
                '/v1/profiles/${Uri.encodeComponent(credentials.profileId)}/snapshot',
              );
        } on DioException catch (error) {
          if (error.response?.statusCode == 401 ||
              error.response?.statusCode == 403) {
            if (!refreshedOnce) {
              refreshedOnce = true;
              try {
                final nextToken = await FinGrowBackendClient.refreshToken(
                  credentials!.accessToken,
                );
                if (nextToken != null && nextToken.isNotEmpty) {
                  credentials = credentials.copyWith(accessToken: nextToken);
                  await BackendSyncCredentials.update(credentials);
                  continue;
                }
              } catch (_) {}
            }
            statusNotifier.value = const VaultSyncStatus(
              state: 'error',
              message: 'Session expired. Sign in again to resume sync.',
            );
            return false;
          }
          rethrow;
        }
        final remoteInfo = remoteResponse.data ?? const <String, dynamic>{};
        final revision = remoteInfo['revision'] as int? ?? 0;
        final envelopeJson = remoteInfo['envelope'];
        final remote = envelopeJson is Map
            ? await _decrypt(
                Map<String, dynamic>.from(envelopeJson),
                credentials,
              )
            : null;
        final local = await _export(database, databaseKey, credentials.profileId, baseline);
        final merged = mergeSyncDatasets(baseline, local, remote);
        if (!_same(local, merged)) {
          await _import(database, databaseKey, credentials.profileId, merged);
        }
        if (remote != null && _same(remote, merged)) {
          await BackendSyncCredentials.update(
            credentials.copyWith(revision: revision, baseline: merged),
          );
          await _clearTombstones(database, credentials.profileId);
          await _syncDocumentsOutOfSnapshot(database, databaseKey, credentials);
          statusNotifier.value = VaultSyncStatus(
            state: 'ok',
            revision: revision,
            syncedAt: DateTime.now(),
          );
          return false;
        }
        final envelope = await _encrypt(merged, credentials);
        try {
          final putResponse =
              await FinGrowBackendClient.authenticated<Map<String, dynamic>>(
                credentials.accessToken,
                '/v1/profiles/${Uri.encodeComponent(credentials.profileId)}/snapshot',
                method: 'PUT',
                data: {'expectedRevision': revision, 'envelope': envelope},
              );
          final saved = putResponse.data ?? const <String, dynamic>{};
          final nextRev = saved['revision'] as int? ?? revision + 1;
          await BackendSyncCredentials.update(
            credentials.copyWith(
              revision: nextRev,
              baseline: merged,
            ),
          );
          await _clearTombstones(database, credentials.profileId);
          await _syncDocumentsOutOfSnapshot(database, databaseKey, credentials);
          statusNotifier.value = VaultSyncStatus(
            state: 'ok',
            revision: nextRev,
            syncedAt: DateTime.now(),
          );
          return true;
        } on DioException catch (error) {
          if (error.response?.statusCode != 409) rethrow;
          baseline = (await BackendSyncCredentials.read())?.baseline ?? baseline;
        }
      }
      const conflictMsg =
          'Another FinGrow device is updating this profile. Sync again in a moment.';
      statusNotifier.value = const VaultSyncStatus(
        state: 'error',
        message: conflictMsg,
      );
      throw StateError(conflictMsg);
    } catch (e) {
      statusNotifier.value = VaultSyncStatus(
        state: 'error',
        message: friendlyError(e),
      );
      rethrow;
    } finally {
      _running = false;
    }
  }


  static String friendlyError(Object error) {
    if (error is StateError) return error.message;
    if (error is FormatException) return error.message;
    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status == 401 || status == 403) {
        return 'Session expired. Sign in again to resume sync.';
      }
      if (status != null) {
        return 'Server sync paused (HTTP $status). Try again shortly.';
      }
      return 'Unable to reach the server. Check your connection and try again.';
    }
    final raw = error.toString().toLowerCase();
    if (raw.contains('sqlite')) {
      return 'Local sync adjustment needed. Tap Sync Now to retry.';
    }
    return 'Unable to sync right now. Check your connection and try again.';
  }

  @visibleForTesting
  static Future<void> importSnapshotForTesting(
    AppDatabase database,
    String databaseKey,
    String targetProfileId,
    SyncDataset dataset,
  ) =>
      _import(database, databaseKey, targetProfileId, dataset);

  static Future<void> _clearTombstones(
    AppDatabase database,
    String profileId,
  ) async {
    await database.customUpdate(
      'DELETE FROM "sync_tombstones" WHERE profile_id = ?',
      variables: [Variable.withString(profileId)],
      updates: {database.syncTombstones},
    );
  }

  static Future<void> _syncDocumentsOutOfSnapshot(
    AppDatabase database,
    String databaseKey,
    BackendSyncCredentials credentials,
  ) async {
    try {
      final remoteDocs = await FinGrowBackendClient.listProfileDocuments(
        token: credentials.accessToken,
        profileId: credentials.profileId,
      );
      final remoteIds = {
        for (final doc in remoteDocs)
          if (doc['id'] != null) doc['id'].toString(),
      };
      final localRows = await database
          .customSelect(
            'SELECT * FROM "documents" WHERE profile_id = ?',
            variables: [Variable.withString(credentials.profileId)],
          )
          .get();

      for (final row in localRows) {
        final d = _normalizeRow(row.data);
        final docId = d['id']?.toString() ?? '';
        if (docId.isEmpty) continue;
        final path = (d['encryptedFilePath'] ?? d['encrypted_file_path'] ?? '')
            .toString();
        final fileExists = path.isNotEmpty && await File(path).exists();
        if (fileExists && !remoteIds.contains(docId)) {
          final clearBytes = await DocumentVaultService.decrypt(
            encryptedPath: path,
            documentId: docId,
            profileId: credentials.profileId,
            databaseKey: databaseKey,
          );
          final docEnvelope = await FinGrowBackendClient.encryptEnvelope(
            payload: {
              'id': docId,
              'title': d['title'],
              'category': d['category'],
              'fileName': d['fileName'],
              'mimeType': d['mimeType'],
              'fileData': base64Encode(clearBytes),
            },
            syncKeyHex: credentials.syncKey,
            profileId: credentials.profileId,
          );
          await FinGrowBackendClient.uploadEncryptedProfileDocument(
            token: credentials.accessToken,
            profileId: credentials.profileId,
            id: docId,
            title: (d['title'] ?? 'Document').toString(),
            category: (d['category'] ?? 'other').toString(),
            fileName: (d['fileName'] ?? 'document').toString(),
            mimeType: (d['mimeType'] ?? 'application/octet-stream').toString(),
            fileSize: clearBytes.length,
            encryptedEnvelope: docEnvelope,
          );
        } else if (!fileExists && remoteIds.contains(docId)) {
          final remote = await FinGrowBackendClient.downloadProfileDocument(
            token: credentials.accessToken,
            profileId: credentials.profileId,
            docId: docId,
          );
          if (remote == null) continue;
          Uint8List? bytes;
          if (remote['encryptedEnvelope'] is Map) {
            final decrypted = await FinGrowBackendClient.decryptEnvelope(
              envelope: Map<String, dynamic>.from(
                remote['encryptedEnvelope'] as Map,
              ),
              syncKeyHex: credentials.syncKey,
              profileId: credentials.profileId,
            );
            final b64 = decrypted['fileData']?.toString() ?? '';
            if (b64.isNotEmpty) bytes = Uint8List.fromList(base64Decode(b64));
          } else {
            final b64 =
                (remote['base64Content'] ?? remote['contentBase64'] ?? '')
                    .toString();
            if (b64.isNotEmpty) bytes = Uint8List.fromList(base64Decode(b64));
          }
          if (bytes != null && bytes.isNotEmpty) {
            final stored = await DocumentVaultService.encryptAndStore(
              clearBytes: bytes,
              documentId: docId,
              profileId: credentials.profileId,
              databaseKey: databaseKey,
            );
            await database.customUpdate(
              'UPDATE "documents" SET encrypted_file_path = ? WHERE id = ?',
              variables: [
                Variable.withString(stored.path),
                Variable.withString(docId),
              ],
              updates: {database.documents},
            );
          }
        }
      }
    } catch (_) {

    }
  }

  static Future<SyncDataset> _export(
    AppDatabase database,
    String databaseKey,
    String targetProfileId,
    SyncDataset? baseline,
  ) async {
    final collections = <String, List<SyncRecord>>{};
    for (final entry in _collectionToTable.entries) {
      final table = entry.value;
      final schema = await database.customSelect('PRAGMA table_info("$table")').get();
      final hasProfileId = schema.any((col) => col.data['name'] == 'profile_id');
      final hasActiveProfile = schema.any((col) => col.data['name'] == 'active_profile_id');

      List<QueryRow> rows;
      if (hasProfileId) {
        rows = await database
            .customSelect('SELECT * FROM "$table" WHERE profile_id = ?', variables: [Variable.withString(targetProfileId)])
            .get();
      } else if (hasActiveProfile) {
        rows = await database
            .customSelect('SELECT * FROM "$table" WHERE active_profile_id = ?', variables: [Variable.withString(targetProfileId)])
            .get();
      } else if (table == 'profiles') {
        rows = await database
            .customSelect('SELECT * FROM "$table" WHERE id = ?', variables: [Variable.withString(targetProfileId)])
            .get();
      } else {
        rows = await database
            .customSelect('SELECT * FROM "$table"')
            .get();
      }

      collections[entry.key] = rows
          .map((row) => _normalizeRow(row.data))
          .toList();
    }
    final preferenceRows = collections['preferences'] ?? const <SyncRecord>[];
    if (preferenceRows.isNotEmpty) {
      final selected = Map<String, dynamic>.from(preferenceRows.first);
      selected['id'] = selected['activeProfileId'] ?? selected['id'];
      collections['preferences'] = [selected];
    }
    final documents = collections['documents']!;
    for (final document in documents) {
      document.remove('encrypted_file_path');
      document.remove('encryptedFilePath');
      document.remove('fileData');
    }


    final tombstoneRows = await database
        .customSelect(
          'SELECT collection_name, record_id FROM "sync_tombstones" WHERE profile_id = ?',
          variables: [Variable.withString(targetProfileId)],
        )
        .get();
    for (final row in tombstoneRows) {
      final colName = row.data['collection_name']?.toString() ?? '';
      final recId = row.data['record_id']?.toString() ?? '';
      if (colName.isEmpty || recId.isEmpty) continue;
      final list = collections.putIfAbsent(colName, () => <SyncRecord>[]);
      if (!list.any((item) => '${item['id']}' == recId)) {
        list.add({'id': recId, syncTombstoneKey: true});
      }
    }


    final previous = _readCollections(baseline);
    for (final name in {...previous.keys, ...collections.keys}) {
      final oldItems = {
        for (final item in previous[name] ?? const <SyncRecord>[])
          if (item['id'] != null) '${item['id']}': item,
      };
      final items = collections[name];
      if (items == null) {
        collections[name] = (previous[name] ?? const <SyncRecord>[])
            .map((row) => Map<String, dynamic>.from(row))
            .toList();
      } else {
        collections[name] = items.map((row) {
          final old = oldItems['${row['id']}'];
          return {...?old, ...row};
        }).toList();
      }
    }
    return {'formatVersion': 1, 'collections': collections};
  }

  static SyncRecord _normalizeRow(Map<String, dynamic> source) {
    final result = <String, dynamic>{};
    for (final entry in source.entries) {
      final name = _camel(entry.key);
      final value = entry.value;
      if (value == null) {
        result[name] = null;
      } else if (_booleanFields.contains(name)) {
        result[name] = value == true || value == 1;
      } else if (_isDateField(name) && value is int) {
        result[name] = DateTime.fromMillisecondsSinceEpoch(
          value * 1000,
          isUtc: true,
        ).toIso8601String();
      } else {
        result[name] = value;
      }
    }
    if (result.containsKey('cardNetwork')) {
      result['network'] = result.remove('cardNetwork').toString().toLowerCase();
    }
    return result;
  }

  static Future<void> _import(
    AppDatabase database,
    String databaseKey,
    String targetProfileId,
    SyncDataset dataset,
  ) async {
    final collections = _readCollections(dataset);
    final rowsByTable = <String, List<Map<String, dynamic>>>{};
    final createdFiles = <String>[];
    final oldDocRows = await database
        .customSelect('SELECT id, encrypted_file_path FROM "documents" WHERE profile_id = ?', variables: [Variable.withString(targetProfileId)])
        .get();
    final existingPathsById = <String, String>{
      for (final row in oldDocRows)
        if (row.data['id'] != null && row.data['encrypted_file_path'] != null)
          row.data['id'].toString(): row.data['encrypted_file_path'].toString(),
    };
    final oldPaths = existingPathsById.values.toList();

    for (final entry in _collectionToTable.entries) {
      final rows = (collections[entry.key] ?? const <SyncRecord>[])
          .where((row) => !isSyncTombstone(row))
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      for (final row in rows) {
        _normalizeIncomingRecord(
          entry.key,
          row,
          targetProfileId: targetProfileId,
        );
      }
      if (entry.key == 'documents') {
        for (final row in rows) {
          final docId = row['id']?.toString() ?? '';
          final fileData = row.remove('fileData');
          if (fileData is String && fileData.isNotEmpty) {
            final file = await DocumentVaultService.encryptAndStore(
              clearBytes: Uint8List.fromList(base64Decode(fileData)),
              documentId: docId,
              profileId: (row['profileId'] ?? targetProfileId).toString(),
              databaseKey: databaseKey,
              storageName:
                  '${docId}_sync_${DateTime.now().microsecondsSinceEpoch}',
            );
            row['encryptedFilePath'] = file.path;
            createdFiles.add(file.path);
          } else {
            row['encryptedFilePath'] = existingPathsById[docId] ?? '';
          }
        }
      }
      rowsByTable[entry.value] = rows;
    }


    final validAccountIds = {
      for (final r in rowsByTable['accounts'] ?? const <Map<String, dynamic>>[])
        if (r['id'] != null) '${r['id']}',
    };
    final validCardIds = {
      for (final r in rowsByTable['cards'] ?? const <Map<String, dynamic>>[])
        if (r['id'] != null) '${r['id']}',
    };
    final validGroupIds = {
      for (final r
          in rowsByTable['split_groups'] ?? const <Map<String, dynamic>>[])
        if (r['id'] != null) '${r['id']}',
    };

    rowsByTable['transactions'] = [
      for (final row
          in rowsByTable['transactions'] ?? const <Map<String, dynamic>>[])
        if (validAccountIds.contains('${row['accountId'] ?? ''}'))
          if (row['destinationAccountId'] != null &&
              !validAccountIds.contains('${row['destinationAccountId']}'))
            {...row, 'destinationAccountId': null}
          else
            row,
    ];
    for (final row
        in rowsByTable['subscriptions'] ?? const <Map<String, dynamic>>[]) {
      if (row['cardId'] != null && !validCardIds.contains('${row['cardId']}')) {
        row['cardId'] = null;
      }
      if (row['accountId'] != null &&
          !validAccountIds.contains('${row['accountId']}')) {
        row['accountId'] = null;
      }
    }
    rowsByTable['split_expenses'] = [
      for (final row
          in rowsByTable['split_expenses'] ?? const <Map<String, dynamic>>[])
        if (validGroupIds.contains('${row['groupId'] ?? ''}')) row,
    ];

    try {
      final columnsByTable = <String, Map<String, _ColumnMeta>>{};
      for (final table in _tableOrder) {
        final schema = await database
            .customSelect('PRAGMA table_info("$table")')
            .get();
        columnsByTable[table] = {
          for (final row in schema)
            row.data['name'] as String: _ColumnMeta(
              name: row.data['name'] as String,
              type: (row.data['type'] as String? ?? '').toUpperCase(),
              notNull: row.data['notnull'] == 1,
              hasDefault: row.data['dflt_value'] != null,
            ),
        };
      }
      final hasIncomingProfiles =
          (rowsByTable['profiles'] ?? const <Map<String, dynamic>>[]).isNotEmpty;
      final incomingUserIds = {
        for (final r in rowsByTable['users'] ?? const <Map<String, dynamic>>[])
          if (r['id'] != null) '${r['id']}',
      };

      await database.transaction(() async {
        for (final table in _tableOrder.reversed) {
          final allowed = columnsByTable[table]!;
          if (table == 'split_expenses') {
            await database.customUpdate(
              'DELETE FROM "split_expenses" WHERE group_id IN (SELECT id FROM "split_groups" WHERE profile_id = ?)',
              variables: [Variable.withString(targetProfileId)],
              updates: database.allTables.toSet(),
            );
          } else if (allowed.containsKey('profile_id')) {
            await database.customUpdate(
              'DELETE FROM "$table" WHERE profile_id = ?',
              variables: [Variable.withString(targetProfileId)],
              updates: database.allTables.toSet(),
            );
          } else if (allowed.containsKey('active_profile_id')) {
            await database.customUpdate(
              'DELETE FROM "$table" WHERE active_profile_id = ?',
              variables: [Variable.withString(targetProfileId)],
              updates: database.allTables.toSet(),
            );
          } else if (table == 'profiles' && hasIncomingProfiles) {
            await database.customUpdate(
              'DELETE FROM "$table" WHERE id = ?',
              variables: [Variable.withString(targetProfileId)],
              updates: database.allTables.toSet(),
            );
          }
        }


        for (final profile
            in rowsByTable['profiles'] ?? const <Map<String, dynamic>>[]) {
          final uid = '${profile['userId'] ?? ''}';
          if (uid.isNotEmpty && !incomingUserIds.contains(uid)) {
            await database.customInsert(
              'INSERT OR IGNORE INTO "users" (id, email, full_name) VALUES (?, ?, ?)',
              variables: [
                Variable.withString(uid),
                Variable.withString(''),
                Variable.withString('FinGrow User'),
              ],
              updates: {database.users},
            );
          }
        }

        for (final table in _tableOrder) {
          final allowed = columnsByTable[table]!;
          for (final row
              in rowsByTable[table] ?? const <Map<String, dynamic>>[]) {
            final sqlRow = <String, Object?>{};
            for (final entry in row.entries) {
              final column = _snake(entry.key);
              final meta = allowed[column];
              if (meta == null) continue;
              final converted = _sqlValue(entry.key, entry.value, meta);
              if (converted == null && meta.notNull) {
                if (meta.hasDefault) continue;
                sqlRow[column] = _defaultForColumn(meta.type);
              } else {
                sqlRow[column] = converted;
              }
            }
            if (sqlRow.isEmpty) continue;
            final columns = sqlRow.keys.toList();
            final quoted = columns.map((column) => '"$column"').join(', ');
            final placeholders = List.filled(columns.length, '?').join(', ');
            await database.customInsert(
              'INSERT OR REPLACE INTO "$table" ($quoted) VALUES ($placeholders)',
              variables: [
                for (final column in columns) Variable(sqlRow[column]),
              ],
              updates: database.allTables.toSet(),
            );
          }
        }
      });
      database.markTablesUpdated(database.allTables);
    } catch (_) {
      for (final path in createdFiles) {
        try {
          await DocumentVaultService.delete(path);
        } catch (_) {}
      }
      rethrow;
    }

    final retainedPaths = {
      for (final row in rowsByTable['documents'] ?? const <Map<String, dynamic>>[])
        if (row['encryptedFilePath'] != null) row['encryptedFilePath'].toString(),
    };
    for (final path in oldPaths) {
      if (path.isEmpty || retainedPaths.contains(path)) continue;
      try {
        await DocumentVaultService.delete(path);
      } catch (_) {}
    }
  }

  static Future<Map<String, dynamic>> _encrypt(
    SyncDataset dataset,
    BackendSyncCredentials credentials,
  ) async {
    final iv = _cipher.newNonce();
    final box = await _cipher.encrypt(
      utf8.encode(jsonEncode(dataset)),
      secretKey: SecretKey(_decodeHex(credentials.syncKey)),
      nonce: iv,
      aad: utf8.encode('FinGrow:sync:v1:${credentials.profileId}'),
    );
    return {
      'formatVersion': 1,
      'iv': base64Encode(iv),
      'ciphertext': base64Encode([...box.cipherText, ...box.mac.bytes]),
    };
  }

  static Future<SyncDataset> _decrypt(
    Map<String, dynamic> envelope,
    BackendSyncCredentials credentials,
  ) async {
    if (envelope['formatVersion'] != 1) {
      throw const FormatException(
        'This sync snapshot version is not supported.',
      );
    }
    final combined = base64Decode(envelope['ciphertext'] as String);
    if (combined.length < 16) {
      throw const FormatException('The sync snapshot is incomplete.');
    }
    final clear = await _cipher.decrypt(
      SecretBox(
        combined.sublist(0, combined.length - 16),
        nonce: base64Decode(envelope['iv'] as String),
        mac: Mac(combined.sublist(combined.length - 16)),
      ),
      secretKey: SecretKey(_decodeHex(credentials.syncKey)),
      aad: utf8.encode('FinGrow:sync:v1:${credentials.profileId}'),
    );
    final parsed = jsonDecode(utf8.decode(clear));
    if (parsed is! Map<String, dynamic> || parsed['formatVersion'] != 1) {
      throw const FormatException('The encrypted sync snapshot is invalid.');
    }
    return parsed;
  }

  static List<int> _decodeHex(String key) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
      throw const FormatException('The saved sync key is invalid.');
    }
    return [
      for (var i = 0; i < key.length; i += 2)
        int.parse(key.substring(i, i + 2), radix: 16),
    ];
  }

  static Map<String, List<SyncRecord>> _readCollections(SyncDataset? dataset) {
    final raw = dataset?['collections'];
    if (raw is! Map) return {};
    return {
      for (final entry in raw.entries)
        if (entry.value is List)
          entry.key.toString(): (entry.value as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList(),
    };
  }

  static bool _same(Object? left, Object? right) =>
      jsonEncode(_sort(left)) == jsonEncode(_sort(right));

  static Object? _sort(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      return {for (final key in keys) key: _sort(value[key])};
    }
    if (value is List) return value.map(_sort).toList();
    return value;
  }

  static String _camel(String value) => value.replaceAllMapped(
    RegExp(r'_([a-z])'),
    (match) => match.group(1)!.toUpperCase(),
  );

  static String _snake(String value) => value.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (match) => '_${match.group(0)!.toLowerCase()}',
  );

  static void _normalizeIncomingRecord(
    String collection,
    Map<String, dynamic> row, {
    required String targetProfileId,
  }) {
    if (row['id'] != null) row['id'] = '${row['id']}';

    const profileScoped = {
      'accounts',
      'cards',
      'transactions',
      'plans',
      'goals',
      'splitGroups',
      'documents',
      'subscriptions',
      'emis',
      'valuationSnapshots',
      'investments',
      'investmentTransactions',
    };
    if (profileScoped.contains(collection)) {
      final rawProfile = row['profileId'] ?? row['profile'];
      row['profileId'] = (rawProfile == null || '$rawProfile'.trim().isEmpty)
          ? targetProfileId
          : '$rawProfile';
    }

    switch (collection) {
      case 'users':
        row['email'] = (row['email'] ?? '').toString();
        row['fullName'] =
            (row['fullName'] ?? row['name'] ?? 'FinGrow User').toString();
      case 'profiles':
        row['userId'] = (row['userId'] ?? '').toString();
        row['name'] = (row['name'] ?? 'Personal').toString();
        row['kind'] = (row['kind'] ?? 'personal').toString();
      case 'accounts':
        if (row['type'] == 'credit-card') row['type'] = 'credit';
        row['type'] = (row['type'] ?? 'bank').toString();
        row['name'] = (row['name'] ?? 'Account').toString();
        row['institution'] = (row['institution'] ?? '').toString();
        row['currency'] = (row['currency'] ?? 'INR').toString();
        row['balanceMinor'] = (row['balanceMinor'] as num?)?.round() ?? 0;
      case 'cards':
        if (row['kind'] == 'prepaid') row['kind'] = 'loyalty';
        row['kind'] = (row['kind'] ?? 'credit').toString();
        row['name'] =
            (row['name'] ?? row['nickname'] ?? row['issuer'] ?? 'Card')
                .toString();
        final network = row['network'] ?? row['cardNetwork'];
        if (network != null && '$network'.trim().isNotEmpty) {
          row['cardNetwork'] = network.toString().toUpperCase();
        }
        row['limitMinor'] = (row['limitMinor'] as num?)?.round() ?? 0;
        row['outstandingMinor'] =
            (row['outstandingMinor'] as num?)?.round() ?? 0;
      case 'transactions':
        row['accountId'] =
            (row['accountId'] ?? row['account'] ?? '').toString();
        final dest = row['destinationAccountId'] ?? row['destinationAccount'];
        row['destinationAccountId'] =
            dest == null || '$dest'.trim().isEmpty ? null : '$dest';
        row['notes'] ??= row['note'];
        row['type'] = (row['type'] ?? 'expense').toString();
        row['amountMinor'] = (row['amountMinor'] as num?)?.round() ?? 0;
        row['category'] = (row['category'] ?? 'Other').toString();
        row['occurredAt'] ??= row['date'] ?? DateTime.now().toIso8601String();
      case 'goals':
        row['title'] = (row['title'] ?? 'Goal').toString();
        row['targetAmountMinor'] =
            (row['targetAmountMinor'] as num?)?.round() ?? 0;
        row['targetDate'] ??= DateTime.now().toIso8601String();
      case 'splitGroups':
        row['name'] = (row['name'] ?? 'Split Group').toString();
        if (row['membersJson'] == null) {
          final members = row['members'];
          row['membersJson'] = members is String
              ? members
              : jsonEncode(members is List ? members : const []);
        }
      case 'splitExpenses':
        if (row['groupId'] != null) row['groupId'] = '${row['groupId']}';
        row['title'] = (row['title'] ?? 'Expense').toString();
        row['amountMinor'] = (row['amountMinor'] as num?)?.round() ?? 0;
        row['paidByName'] =
            (row['paidByName'] ?? row['paidBy'] ?? 'Member').toString();
        row['occurredAt'] ??= row['date'] ?? DateTime.now().toIso8601String();
      case 'documents':
        row['title'] = (row['title'] ?? 'Document').toString();
        row['category'] = (row['category'] ?? 'other').toString();
        row['fileName'] = (row['fileName'] ?? 'document').toString();
        row['mimeType'] =
            (row['mimeType'] ?? 'application/octet-stream').toString();
        row['fileSize'] = (row['fileSize'] as num?)?.round() ?? 0;
      case 'subscriptions':
        row['merchant'] = (row['merchant'] ?? 'Subscription').toString();
        row['amountMinor'] = (row['amountMinor'] as num?)?.round() ?? 0;
      case 'emis':
        row['name'] = (row['name'] ?? 'EMI').toString();
        row['principalMinor'] = (row['principalMinor'] as num?)?.round() ?? 0;
        row['outstandingMinor'] =
            (row['outstandingMinor'] as num?)?.round() ?? 0;
        row['annualInterestBps'] =
            (row['annualInterestBps'] as num?)?.round() ?? 0;
        row['monthlyEmiMinor'] = (row['monthlyEmiMinor'] as num?)?.round() ?? 0;
        row['nextDueAt'] ??= DateTime.now().toIso8601String();
      case 'preferences':
        if (row['notificationsEnabled'] == null &&
            row['notifications'] != null) {
          row['notificationsEnabled'] = row['notifications'];
        }
        final mins = int.tryParse('${row['autoLockMinutes'] ?? ''}');
        if (mins == null || ![1, 3, 5, 10, 30].contains(mins)) {
          row['autoLockMinutes'] = '3';
        }
        row['activeProfileId'] =
            (row['activeProfileId'] ?? targetProfileId).toString();
        row['id'] ??= targetProfileId;
      case 'valuationSnapshots':
        row['date'] ??=
            row['recordedAt'] ??
            row['createdAt'] ??
            DateTime.now().toIso8601String();
        row['portfolioValueMinor'] =
            ((row['portfolioValueMinor'] ?? row['totalValueMinor']) as num?)
                    ?.round() ??
                0;
        row['netFlowMinor'] = (row['netFlowMinor'] as num?)?.round() ?? 0;
      case 'investments':
        final avgMinor =
            ((row['averagePriceMinor'] ?? row['avgPriceMinor']) as num?)
                    ?.round() ??
                0;
        row['symbol'] = (row['symbol'] ?? 'ASSET').toString();
        row['name'] = (row['name'] ?? row['symbol'] ?? '').toString();
        row['assetType'] = (row['assetType'] ?? 'Stock').toString();
        row['quantity'] = (row['quantity'] as num?)?.toDouble() ?? 0.0;
        row['averagePriceMinor'] = avgMinor;
        row['currentPriceMinor'] =
            (row['currentPriceMinor'] as num?)?.round() ?? avgMinor;
      case 'investmentTransactions':
        row['symbol'] = (row['symbol'] ?? 'ASSET').toString();
        row['assetType'] = (row['assetType'] ?? 'Stock').toString();
        row['action'] = (row['action'] ?? 'buy').toString();
        row['quantity'] = (row['quantity'] as num?)?.toDouble() ?? 0.0;
        row['priceMinor'] = (row['priceMinor'] as num?)?.round() ?? 0;
        row['notes'] ??= row['note'];
        row['occurredAt'] ??= DateTime.now().toIso8601String();
      case 'notificationCandidates':
        row['packageName'] =
            (row['packageName'] ?? 'com.fingrow.app').toString();
        row['title'] = (row['title'] ?? '').toString();
        row['body'] = (row['body'] ?? '').toString();
        row['postTime'] ??= DateTime.now().toIso8601String();
    }
  }

  static bool _isDateField(String name) =>
      name.endsWith('At') ||
      name.endsWith('Date') ||
      name == 'postTime' ||
      name == 'date';

  static Object? _defaultForColumn(String sqlType) {
    if (sqlType.contains('INT')) return 0;
    if (sqlType.contains('REAL') ||
        sqlType.contains('FLOA') ||
        sqlType.contains('DOUB')) {
      return 0.0;
    }
    return '';
  }

  static Object? _sqlValue(String name, Object? value, _ColumnMeta meta) {
    if (value == null) return null;
    if (_isDateField(name)) {
      if (value is DateTime) return value.millisecondsSinceEpoch ~/ 1000;
      if (value is num) {
        final raw = value.toInt();
        return raw > 1000000000000 ? raw ~/ 1000 : raw;
      }
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed.millisecondsSinceEpoch ~/ 1000;
        final numeric = int.tryParse(value);
        if (numeric != null) {
          return numeric > 1000000000000 ? numeric ~/ 1000 : numeric;
        }
        return DateTime.now().millisecondsSinceEpoch ~/ 1000;
      }
    }
    if (_booleanFields.contains(name)) {
      if (value is bool) return value ? 1 : 0;
      if (value is num) return value != 0 ? 1 : 0;
    }
    if (meta.type.contains('INT') && value is num && value is! int) {
      return value.round();
    }
    if ((meta.type.contains('REAL') ||
            meta.type.contains('FLOA') ||
            meta.type.contains('DOUB')) &&
        value is int) {
      return value.toDouble();
    }
    if (meta.type.contains('TEXT') && value is! String) {
      return '$value';
    }
    return value;
  }
}

class _ColumnMeta {
  const _ColumnMeta({
    required this.name,
    required this.type,
    required this.notNull,
    required this.hasDefault,
  });

  final String name;
  final String type;
  final bool notNull;
  final bool hasDefault;
}
