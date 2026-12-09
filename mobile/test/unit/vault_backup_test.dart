import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:drift/native.dart';
import 'package:fingrow/core/database/database.dart';
import 'package:fingrow/core/encryption/document_vault_service.dart';
import 'package:fingrow/core/encryption/vault_backup_service.dart';
import 'package:fingrow/core/encryption/vault_cipher.dart';

class _MockPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final Directory tempDir;

  _MockPathProviderPlatform(this.tempDir);

  @override
  Future<String?> getApplicationDocumentsPath() async => tempDir.path;

  @override
  Future<String?> getTemporaryPath() async => tempDir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VaultBackupService Tests', () {
    late AppDatabase db;
    late Directory testDir;

    setUp(() async {
      testDir = await Directory.systemTemp.createTemp('fingrow_backup_test_');
      PathProviderPlatform.instance = _MockPathProviderPlatform(testDir);
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
      if (testDir.existsSync()) {
        await testDir.delete(recursive: true);
      }
    });

    test('Exports encrypted .fgvault and restores data cleanly with password', () async {
      const email = 'user@fingrow.local';
      const password = 'StrongPassword123!';


      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'user-1',
              email: email,
              fullName: 'Harish Tester',
            ),
          );

      await db.into(db.profiles).insert(
            ProfilesCompanion.insert(
              id: 'profile-1',
              userId: 'user-1',
              name: 'Personal',
              kind: 'personal',
            ),
          );

      await db.into(db.investmentHoldings).insert(
        InvestmentHoldingsCompanion.insert(
          id: 'holding-1',
          profileId: 'profile-1',
          symbol: 'NIFTYBEES',
          assetType: 'ETF',
          quantity: 5,
          averagePriceMinor: 250000,
          currentPriceMinor: 270000,
        ),
      );

      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: 'acc-1',
              profileId: 'profile-1',
              name: 'Savings',
              institution: 'HDFC',
              type: 'bank',
            ),
          );

      await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              id: 'tx-1',
              profileId: 'profile-1',
              accountId: 'acc-1',
              type: 'expense',
              amountMinor: 45000,
              category: 'Dining',
              occurredAt: DateTime.now(),
            ),
          );


      final backupFile = await VaultBackupService.exportBackup(
        db: db,
        masterPassword: password,
        email: email,
        targetDirectory: Directory.systemTemp,
      );

      expect(backupFile.existsSync(), isTrue);
      final content = await backupFile.readAsString();
      expect(content.contains('ciphertext'), isTrue);
      expect(content.contains('45000'), isFalse);


      final freshDb = AppDatabase(NativeDatabase.memory());
      final restoredTxCount = await VaultBackupService.restoreBackup(
        db: freshDb,
        fileContent: content,
        masterPassword: password,
        email: email,
      );

      expect(restoredTxCount, 1);
      final restoredAccounts = await freshDb.select(freshDb.accounts).get();
      expect(restoredAccounts.length, 1);
      expect(restoredAccounts.first.name, 'Savings');

      final restoredTx = await freshDb.select(freshDb.transactions).get();
      expect(restoredTx.length, 1);
      expect(restoredTx.first.amountMinor, 45000);
      final restoredHoldings = await freshDb.select(freshDb.investmentHoldings).get();
      expect(restoredHoldings, hasLength(1));
      expect(restoredHoldings.single.symbol, 'NIFTYBEES');
      expect(restoredHoldings.single.currentPriceMinor, 270000);

      await freshDb.close();
      if (backupFile.existsSync()) await backupFile.delete();
    });

    test('Round-trips backup with attachment across different vault keys', () async {
      const email = 'user@fingrow.local';
      const password = 'StrongPassword123!';
      const sourceDbKey = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
      const destDbKey = 'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210';


      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'user-1',
              email: email,
              fullName: 'Harish Tester',
            ),
          );
      await db.into(db.profiles).insert(
            ProfilesCompanion.insert(
              id: 'profile-1',
              userId: 'user-1',
              name: 'Personal',
              kind: 'personal',
            ),
          );

      final originalAttachmentBytes = Uint8List.fromList(
        List.generate(128, (i) => (i * 7 + 13) % 256),
      );

      final storedFile = await DocumentVaultService.encryptAndStore(
        clearBytes: originalAttachmentBytes,
        documentId: 'doc-1',
        profileId: 'profile-1',
        databaseKey: sourceDbKey,
      );

      await db.into(db.documents).insert(
            DocumentsCompanion.insert(
              id: 'doc-1',
              profileId: 'profile-1',
              title: 'Invoice Receipt',
              category: 'tax',
              fileName: 'receipt.pdf',
              fileSize: originalAttachmentBytes.length,
              mimeType: 'application/pdf',
              encryptedFilePath: storedFile.path,
            ),
          );


      final backupFile = await VaultBackupService.exportBackup(
        db: db,
        masterPassword: password,
        email: email,
        databaseKey: sourceDbKey,
        targetDirectory: Directory.systemTemp,
      );

      expect(backupFile.existsSync(), isTrue);
      final content = await backupFile.readAsString();


      final destDb = AppDatabase.inMemory();
      final restoredTxCount = await VaultBackupService.restoreBackup(
        db: destDb,
        fileContent: content,
        masterPassword: password,
        email: email,
        databaseKey: destDbKey,
      );

      expect(restoredTxCount, 0);
      final restoredDocs = await destDb.select(destDb.documents).get();
      expect(restoredDocs.length, 1);
      final restoredDoc = restoredDocs.first;
      expect(restoredDoc.id, 'doc-1');
      expect(restoredDoc.title, 'Invoice Receipt');
      expect(restoredDoc.encryptedFilePath, isNot(storedFile.path));


      final restoredBytes = await DocumentVaultService.decrypt(
        encryptedPath: restoredDoc.encryptedFilePath,
        documentId: restoredDoc.id,
        profileId: restoredDoc.profileId,
        databaseKey: destDbKey,
      );
      expect(restoredBytes, originalAttachmentBytes);


      final existingDestDocFile = await DocumentVaultService.encryptAndStore(
        clearBytes: Uint8List.fromList([1, 2, 3, 4, 5]),
        documentId: 'doc-existing',
        profileId: 'profile-1',
        databaseKey: destDbKey,
      );

      await destDb.into(destDb.documents).insert(
            DocumentsCompanion.insert(
              id: 'doc-existing',
              profileId: 'profile-1',
              title: 'Existing Doc',
              category: 'other',
              fileName: 'existing.txt',
              fileSize: 5,
              mimeType: 'text/plain',
              encryptedFilePath: existingDestDocFile.path,
            ),
          );


      final corruptDestBackupFile = await VaultBackupService.exportBackup(
        db: destDb,
        masterPassword: password,
        email: email,
        databaseKey: destDbKey,
        targetDirectory: Directory.systemTemp,
      );
      final corruptRawJson = await File(corruptDestBackupFile.path).readAsString();
      expect(corruptRawJson, isNotEmpty);

      final cipher = VaultCipher();
      final salt = cipher.generateSalt();
      final key = await cipher.deriveKey(password, salt);
      final badData = <String, Object?>{
        'app': 'FinGrow',
        'dataVersion': 2,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'tables': {
          'users': [
            {'id': 'user-1', 'email': email, 'fullName': 'Name', 'nonExistentCol': 'bad'}
          ],
          'profiles': [
            {'id': 'profile-1', 'userId': 'user-1', 'name': 'Personal', 'kind': 'personal'}
          ],
          'accounts': <Map<String, Object?>>[],
          'cards': <Map<String, Object?>>[],
          'transactions': <Map<String, Object?>>[],
          'plans': <Map<String, Object?>>[],
          'goals': <Map<String, Object?>>[],
          'split_groups': <Map<String, Object?>>[],
          'split_expenses': <Map<String, Object?>>[],
          'documents': <Map<String, Object?>>[],
          'subscriptions': <Map<String, Object?>>[],
          'emis': <Map<String, Object?>>[],
          'preferences_table': <Map<String, Object?>>[],
          'notification_candidates': <Map<String, Object?>>[],
          'valuation_snapshots': <Map<String, Object?>>[],
        },
        'documentFiles': <String, String>{},
      };
      final encryptedBadPayload = await cipher.encrypt(
        plaintext: jsonEncode(badData),
        key: key,
        salt: salt,
        email: email,
      );
      final corruptContent = jsonEncode(encryptedBadPayload.toJson(email: email));

      await expectLater(
        VaultBackupService.restoreBackup(
          db: destDb,
          fileContent: corruptContent,
          masterPassword: password,
          email: email,
          databaseKey: destDbKey,
        ),
        throwsA(isA<FormatException>().having((error) => error.message, 'message', contains('nonExistentCol'))),
      );


      final docsAfterFail = await destDb.select(destDb.documents).get();
      expect(docsAfterFail.length, 2);
      expect(docsAfterFail.map((d) => d.id).toSet(), containsAll(['doc-1', 'doc-existing']));
      expect(existingDestDocFile.existsSync(), isTrue);

      final existingDecrypted = await DocumentVaultService.decrypt(
        encryptedPath: existingDestDocFile.path,
        documentId: 'doc-existing',
        profileId: 'profile-1',
        databaseKey: destDbKey,
      );
      expect(existingDecrypted, [1, 2, 3, 4, 5]);


      await DocumentVaultService.delete(restoredDoc.encryptedFilePath);
      await DocumentVaultService.delete(existingDestDocFile.path);
      await DocumentVaultService.delete(storedFile.path);
      await destDb.close();
      if (backupFile.existsSync()) await backupFile.delete();
    });
  });
}
