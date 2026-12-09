import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/core/database/database.dart';
import 'package:drift/drift.dart' as drift;

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase Ledger Tests', () {
    test('creates user, profile, accounts, and records ATM cash withdrawal transfer', () async {

      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'user_1',
              email: 'harish@fingrow.local',
              fullName: 'Harish C',
            ),
          );


      await db.into(db.profiles).insert(
            ProfilesCompanion.insert(
              id: 'profile_1',
              userId: 'user_1',
              name: "Harish's Personal",
              kind: 'personal',
            ),
          );


      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: 'acc_bank',
              profileId: 'profile_1',
              name: 'HDFC Everyday Savings',
              institution: 'HDFC Bank',
              type: 'bank',
              balanceMinor: const drift.Value(5000000),
              lastFour: const drift.Value('8192'),
            ),
          );


      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: 'acc_cash',
              profileId: 'profile_1',
              name: 'Cash on Hand',
              institution: 'Cash Wallet',
              type: 'cash',
              balanceMinor: const drift.Value(680000),
            ),
          );


      final bank = await (db.select(db.accounts)..where((a) => a.id.equals('acc_bank'))).getSingle();
      final cash = await (db.select(db.accounts)..where((a) => a.id.equals('acc_cash'))).getSingle();

      expect(bank.balanceMinor, 5000000);
      expect(cash.balanceMinor, 680000);


      const withdrawalAmount = 200000;
      await db.transaction(() async {

        await db.into(db.transactions).insert(
              TransactionsCompanion.insert(
                id: 'tx_atm_1',
                profileId: 'profile_1',
                accountId: 'acc_bank',
                destinationAccountId: const drift.Value('acc_cash'),
                type: 'transfer',
                amountMinor: withdrawalAmount,
                category: 'Banking & Cash Transfer',
                occurredAt: DateTime.now(),
                notes: const drift.Value('ATM cash withdrawal from HDFC ATM'),
                source: const drift.Value('transfer'),
              ),
            );


        await (db.update(db.accounts)..where((a) => a.id.equals('acc_bank'))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(bank.balanceMinor - withdrawalAmount),
          ),
        );


        await (db.update(db.accounts)..where((a) => a.id.equals('acc_cash'))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(cash.balanceMinor + withdrawalAmount),
          ),
        );
      });


      final updatedBank = await (db.select(db.accounts)..where((a) => a.id.equals('acc_bank'))).getSingle();
      final updatedCash = await (db.select(db.accounts)..where((a) => a.id.equals('acc_cash'))).getSingle();

      expect(updatedBank.balanceMinor, 4800000);
      expect(updatedCash.balanceMinor, 880000);


      final initialTotal = bank.balanceMinor + cash.balanceMinor;
      final updatedTotal = updatedBank.balanceMinor + updatedCash.balanceMinor;
      expect(updatedTotal, initialTotal);
    });
  });
}
