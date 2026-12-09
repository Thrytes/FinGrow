import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' as drift;
import 'package:fingrow/core/database/database.dart';
import 'package:fingrow/core/database/database_providers.dart';
import 'package:fingrow/core/encryption/vault_backup_service.dart';

void main() {
  group('FinGrow Offline Accounting End-to-End Workflow', () {
    late AppDatabase db;
    late LedgerService ledger;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      ledger = LedgerService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Complete offline financial workflow: accounts, ATM withdrawal, card payment, cash count, and backup restore', () async {
      const email = 'harish@fingrow.local';
      const password = 'StrongMasterPassword123!';
      const profileId = 'prof-personal-1';
      const bankId = 'acc-hdfc-1';
      const cashId = 'acc-cash-1';
      const cardId = 'card-regalia-1';


      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'user-1',
              email: email,
              fullName: 'Harish',
            ),
          );

      await db.into(db.profiles).insert(
            ProfilesCompanion.insert(
              id: profileId,
              userId: 'user-1',
              name: 'Personal',
              kind: 'personal',
            ),
          );


      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: bankId,
              profileId: profileId,
              name: 'Everyday Savings',
              institution: 'HDFC Bank',
              type: 'bank',
              balanceMinor: const drift.Value(8240000),
              lastFour: const drift.Value('8192'),
            ),
          );


      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: cashId,
              profileId: profileId,
              name: 'Cash on Hand',
              institution: 'Cash Wallet',
              type: 'cash',
              balanceMinor: const drift.Value(680000),
            ),
          );


      final initialAccounts = await db.select(db.accounts).get();
      final initialLiquid = initialAccounts.fold<int>(0, (sum, a) => sum + a.balanceMinor);
      expect(initialLiquid, 8920000);


      await ledger.recordTransfer(
        profileId: profileId,
        fromAccountId: bankId,
        toAccountId: cashId,
        amountMinor: 500000,
        notes: 'ATM Cash Withdrawal',
      );

      final postAtmBank = await (db.select(db.accounts)..where((t) => t.id.equals(bankId))).getSingle();
      final postAtmCash = await (db.select(db.accounts)..where((t) => t.id.equals(cashId))).getSingle();

      expect(postAtmBank.balanceMinor, 7740000);
      expect(postAtmCash.balanceMinor, 1180000);


      expect(postAtmBank.balanceMinor + postAtmCash.balanceMinor, 8920000);


      await ledger.addCard(
        id: cardId,
        profileId: profileId,
        name: 'HDFC Regalia',
        kind: 'credit',
        lastFour: '4821',
        limitMinor: 10000000,
        outstandingMinor: 1500000,
      );

      final card = await (db.select(db.cards)..where((t) => t.id.equals(cardId))).getSingleOrNull();
      expect(card?.outstandingMinor, 1500000);
      final cards = await db.select(db.cards).get();
      expect(cards.length, 1);
      expect(cards.first.outstandingMinor, 1500000);


      await ledger.recordCardPayment(
        profileId: profileId,
        bankAccountId: bankId,
        cardId: cards.first.id,
        amountMinor: 1000000,
      );

      final postPaymentBank = await (db.select(db.accounts)..where((t) => t.id.equals(bankId))).getSingle();
      final postPaymentCard = await (db.select(db.cards)..where((t) => t.id.equals(cards.first.id))).getSingle();

      expect(postPaymentBank.balanceMinor, 6740000);
      expect(postPaymentCard.outstandingMinor, 500000);


      await ledger.reconcileCash(
        profileId: profileId,
        accountId: cashId,
        countedMinor: 1150000,
        reason: 'Missing petty cash expense',
      );

      final postReconcileCash = await (db.select(db.accounts)..where((t) => t.id.equals(cashId))).getSingle();
      expect(postReconcileCash.balanceMinor, 1150000);


      final adjTx = await (db.select(db.transactions)..where((t) => t.category.equals('Adjustment'))).getSingle();
      expect(adjTx.amountMinor, 30000);
      expect(adjTx.type, 'expense');


      final backupFile = await VaultBackupService.exportBackup(
        db: db,
        masterPassword: password,
        email: email,
        targetDirectory: Directory.systemTemp,
      );

      expect(backupFile.existsSync(), isTrue);


      final cleanDb = AppDatabase(NativeDatabase.memory());
      final restoredCount = await VaultBackupService.restoreBackup(
        db: cleanDb,
        fileContent: await backupFile.readAsString(),
        masterPassword: password,
        email: email,
      );

      expect(restoredCount > 0, isTrue);

      final restoredBank = await (cleanDb.select(cleanDb.accounts)..where((t) => t.id.equals(bankId))).getSingle();
      final restoredCash = await (cleanDb.select(cleanDb.accounts)..where((t) => t.id.equals(cashId))).getSingle();
      final restoredCards = await cleanDb.select(cleanDb.cards).get();

      expect(restoredBank.balanceMinor, 6740000);
      expect(restoredCash.balanceMinor, 1150000);
      expect(restoredCards.first.outstandingMinor, 500000);

      await cleanDb.close();
      if (backupFile.existsSync()) await backupFile.delete();
    });
  });
}
