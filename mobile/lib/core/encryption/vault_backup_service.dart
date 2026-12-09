import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/database.dart';
import 'document_vault_service.dart';
import 'vault_cipher.dart';


abstract final class VaultBackupService {
  static const _dataVersion = 3;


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
    'notification_candidates',
    'valuation_snapshots',
    'investment_holdings',
  ];


  static Future<File> exportBackup({
    required AppDatabase db,
    required String masterPassword,
    required String email,
    String? databaseKey,
    Directory? targetDirectory,
  }) async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _tableOrder) {
      final rows = await db.customSelect('SELECT * FROM "$table"').get();
      tables[table] = rows
          .map((row) => Map<String, Object?>.from(row.data))
          .toList();
    }

    final documentFiles = <String, String>{};
    final documents = tables['documents']!;
    if (documents.isNotEmpty && databaseKey == null) {
      throw StateError(
        'The unlocked vault key is required to include documents.',
      );
    }
    for (final document in documents) {
      final id = document['id'] as String;
      final profileId = (document['profile_id'] ?? document['profileId']) as String;
      final path = (document['encrypted_file_path'] ?? document['encryptedFilePath']) as String;
      final clearBytes = await DocumentVaultService.decrypt(
        encryptedPath: path,
        documentId: id,
        profileId: profileId,
        databaseKey: databaseKey!,
      );


      documentFiles[id] = base64Encode(clearBytes);
    }

    final rawVaultData = <String, Object?>{
      'app': 'FinGrow',
      'dataVersion': _dataVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
      'documentFiles': documentFiles,
    };

    final cipher = VaultCipher();
    final salt = cipher.generateSalt();
    final key = await cipher.deriveKey(masterPassword, salt);
    final encryptedPayload = await cipher.encrypt(
      plaintext: jsonEncode(rawVaultData),
      key: key,
      salt: salt,
      email: email,
    );
    final payloadJson = jsonEncode(encryptedPayload.toJson(email: email));

    final directory =
        targetDirectory ?? await getApplicationDocumentsDirectory();
    await directory.create(recursive: true);
    final backupFile = File(
      p.join(
        directory.path,
        'fingrow_vault_${DateTime.now().millisecondsSinceEpoch}.fgvault',
      ),
    );
    await backupFile.writeAsString(payloadJson, flush: true);
    return backupFile;
  }


  static Future<int> restoreBackup({
    required AppDatabase db,
    required String fileContent,
    required String masterPassword,
    required String email,
    String? databaseKey,
  }) async {
    final outer = jsonDecode(fileContent) as Map<String, dynamic>;
    final payload = EncryptedPayload.fromJson(outer);
    final backupEmail = outer['email'] as String? ?? email;
    final cipher = VaultCipher(iterations: payload.iterations);
    final key = await cipher.deriveKey(masterPassword, payload.salt);
    final rawJson = await cipher.decrypt(
      payload: payload,
      key: key,
      email: backupEmail,
    );
    final rawVaultData = jsonDecode(rawJson) as Map<String, dynamic>;
    final decoded = _decodeVaultData(rawVaultData);
    final tables = decoded.$1;
    final documentFiles = decoded.$2;
    if (tables['users']!.isEmpty || tables['profiles']!.isEmpty) {
      throw const FormatException(
        'The backup does not contain a user profile.',
      );
    }

    final documentRows = tables['documents'] ?? const <Map<String, Object?>>[];
    final documentIds = documentRows.map((row) => row['id'] as String).toSet();
    if (documentIds.length != documentFiles.length ||
        !documentIds.containsAll(documentFiles.keys)) {
      throw const FormatException(
        'Backup document records do not match their files.',
      );
    }
    if (documentRows.isNotEmpty && databaseKey == null) {
      throw StateError(
        'Unlock the destination vault before restoring its documents.',
      );
    }

    final oldDocumentRows = await db
        .customSelect('SELECT encrypted_file_path FROM "documents"')
        .get();
    final oldDocumentPaths = oldDocumentRows
        .map((row) => row.data['encrypted_file_path'] ?? row.data['encryptedFilePath'])
        .whereType<String>()
        .toList();
    final createdDocumentPaths = <String>[];

    try {


      final normalizedTables = <String, List<Map<String, Object?>>>{};

      for (final table in _tableOrder) {
        final schemaRows = await db
            .customSelect('PRAGMA table_info("$table")')
            .get();
        final allowedColumns = schemaRows
            .map((row) => row.data['name'] as String)
            .toSet();

        final tableRows = tables[table] ?? const <Map<String, Object?>>[];
        final processedRows = <Map<String, Object?>>[];

        for (final rawRow in tableRows) {
          if (rawRow.isEmpty) {
            throw FormatException('Backup contains empty row in $table.');
          }
          final normalizedRow = _normalizeRowForTable(
            row: rawRow,
            allowedColumns: allowedColumns,
            tableName: table,
          );
          processedRows.add(normalizedRow);
        }
        normalizedTables[table] = processedRows;
      }


      final normalizedDocRows = normalizedTables['documents'] ?? const <Map<String, Object?>>[];
      for (var index = 0; index < normalizedDocRows.length; index++) {
        final row = normalizedDocRows[index];
        final documentId = row['id'] as String;
        final profileId = row['profile_id'] as String;
        final clearBytes = Uint8List.fromList(
          base64Decode(documentFiles[documentId]!),
        );
        final file = await DocumentVaultService.encryptAndStore(
          clearBytes: clearBytes,
          documentId: documentId,
          profileId: profileId,
          databaseKey: databaseKey!,
          storageName:
              '${_safeName(documentId)}_restore_${DateTime.now().microsecondsSinceEpoch}_$index',
        );
        row['encrypted_file_path'] = file.path;
        createdDocumentPaths.add(file.path);
      }


      await db.transaction(() async {
        for (final table in _tableOrder.reversed) {
          await db.customUpdate(
            'DELETE FROM "$table"',
            updates: db.allTables.toSet(),
          );
        }

        for (final table in _tableOrder) {
          for (final row in normalizedTables[table]!) {
            final columns = row.keys.toList();
            final quotedColumns = columns
                .map((column) => '"$column"')
                .join(', ');
            final placeholders = List.filled(columns.length, '?').join(', ');
            final variables = columns
                .map((column) => _variable(row[column]))
                .toList();
            await db.customInsert(
              'INSERT INTO "$table" ($quotedColumns) VALUES ($placeholders)',
              variables: variables,
              updates: db.allTables.toSet(),
            );
          }
        }
      });
      db.markTablesUpdated(db.allTables);
    } catch (_) {
      for (final path in createdDocumentPaths) {
        try {
          await DocumentVaultService.delete(path);
        } catch (_) {}
      }
      rethrow;
    }

    for (final path in oldDocumentPaths) {
      try {
        await DocumentVaultService.delete(path);
      } catch (_) {}
    }
    return (tables['transactions'] ?? const <Map<String, Object?>>[]).length;
  }

  static Map<String, Object?> _normalizeRowForTable({
    required Map<String, Object?> row,
    required Set<String> allowedColumns,
    required String tableName,
  }) {
    final result = <String, Object?>{};

    for (final entry in row.entries) {
      final key = entry.key;
      final val = entry.value;

      String targetCol;
      if (allowedColumns.contains(key)) {
        targetCol = key;
      } else {
        final snake = _toSnakeCase(key);
        if (allowedColumns.contains(snake)) {
          targetCol = snake;
        } else {
          throw FormatException(
            'Backup contains invalid columns for $tableName: $key',
          );
        }
      }


      if (result.containsKey(targetCol) && result[targetCol] != val) {

        if (result[targetCol] == null && val != null) {
          result[targetCol] = val;
        } else if (val != null) {
          throw FormatException(
            'Conflicting values for column $targetCol in $tableName.',
          );
        }
      } else {
        result[targetCol] = val;
      }
    }


    for (final col in result.keys) {
      if (!allowedColumns.contains(col)) {
        throw FormatException(
          'Backup contains invalid columns for $tableName: $col',
        );
      }
    }

    return result;
  }

  static String _toSnakeCase(String input) {
    return input.replaceAllMapped(
      RegExp(r'(?<=[a-z0-9])[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    ).toLowerCase();
  }

  static (Map<String, List<Map<String, Object?>>>, Map<String, String>)
  _decodeVaultData(Map<String, dynamic> raw) {
    if (raw['app'] != 'FinGrow') {
      throw const FormatException('This is not a FinGrow backup.');
    }
    final dataVersion = raw['dataVersion'];
    if (dataVersion == _dataVersion || dataVersion == 2) {
      final rawTables = raw['tables'];
      if (rawTables is! Map<String, dynamic>) {
        throw const FormatException('The backup table data is missing.');
      }
      final tables = <String, List<Map<String, Object?>>>{};
      for (final table in _tableOrder) {
        final entries = rawTables[table];
        if (table == 'investment_holdings' && dataVersion == 2) {
          tables[table] = <Map<String, Object?>>[];
          continue;
        }
        if (entries is! List) {
          throw FormatException('The backup is missing the $table table.');
        }
        tables[table] = entries.map((entry) {
          if (entry is! Map<String, dynamic>) {
            throw FormatException(
              'The $table table contains an invalid record.',
            );
          }
          return Map<String, Object?>.from(entry);
        }).toList();
      }
      final rawFiles = raw['documentFiles'];
      if (rawFiles is! Map<String, dynamic>) {
        throw const FormatException('The encrypted document data is missing.');
      }
      return (
        tables,
        rawFiles.map((id, bytes) {
          if (bytes is! String) {
            throw const FormatException('A backup document is invalid.');
          }
          return MapEntry(id, bytes);
        }),
      );
    }


    if (raw['version'] == 1) return _decodeLegacyV1(raw);
    throw FormatException(
      'Unsupported FinGrow backup version: ${raw['dataVersion']}.',
    );
  }

  static (Map<String, List<Map<String, Object?>>>, Map<String, String>)
  _decodeLegacyV1(Map<String, dynamic> raw) {
    final tables = {
      for (final table in _tableOrder) table: <Map<String, Object?>>[],
    };
    final legacyMap = <String, String>{
      'users': 'users',
      'profiles': 'profiles',
      'accounts': 'accounts',
      'cards': 'cards',
      'transactions': 'transactions',
      'goals': 'goals',
    };
    for (final entry in legacyMap.entries) {
      final rows = raw[entry.key];
      if (rows is! List) continue;
      for (final value in rows) {
        if (value is! Map<String, dynamic>) continue;
        final row = Map<String, Object?>.from(value);
        for (final field in const {
          'createdAt',
          'targetDate',
          'occurredAt',
          'renewalAt',
          'updatedAt',
          'paymentDueAt',
          'nextDueAt',
          'nextRenewalAt',
          'settledAt',
          'postTime',
        }) {
          final date = row[field];
          if (date is String) {
            row[field] = DateTime.parse(date).millisecondsSinceEpoch;
          }
        }
        tables[entry.value]!.add(row);
      }
    }
    return (tables, const <String, String>{});
  }

  static Variable _variable(Object? value) {
    if (value == null) return const Variable<int>(null);
    if (value is int) return Variable.withInt(value);
    if (value is String) return Variable.withString(value);
    if (value is double) return Variable.withReal(value);
    if (value is bool) return Variable.withBool(value);
    if (value is Uint8List) return Variable.withBlob(value);
    throw FormatException('Backup contains an unsupported value type.');
  }

  static String _safeName(String value) {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,128}$').hasMatch(value)) {
      throw const FormatException('Backup contains an invalid document ID.');
    }
    return value;
  }
}
