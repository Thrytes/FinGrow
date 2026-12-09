import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:fingrow/core/database/database.dart';
import 'package:fingrow/core/database/database_providers.dart';
import 'package:fingrow/features/quick_add/quick_add_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QuickAddContent Widget Tests', () {
    late AppDatabase db;
    late LedgerService ledger;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      ledger = LedgerService(db);


      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'user-1',
              email: 'test@fingrow.local',
              fullName: 'Tester',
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


      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: 'acc-cash',
              profileId: 'profile-1',
              name: 'Cash In Hand',
              institution: 'Cash',
              type: 'cash',
              balanceMinor: const drift.Value(50000),
            ),
          );

      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: 'acc-bank-a',
              profileId: 'profile-1',
              name: 'HDFC Savings',
              institution: 'HDFC',
              type: 'bank',
              balanceMinor: const drift.Value(200000),
            ),
          );

      await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              id: 'acc-bank-b',
              profileId: 'profile-1',
              name: 'ICICI Current',
              institution: 'ICICI',
              type: 'bank',
              balanceMinor: const drift.Value(100000),
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    Widget createTestApp(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuickAddContent(),
            ),
          ),
        ),
      );
    }

    testWidgets('1. Untouched default account records expense and debits the first account (Cash)', (tester) async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          ledgerServiceProvider.overrideWithValue(ledger),
          activeProfileIdProvider.overrideWithValue('profile-1'),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container));
      await tester.pumpAndSettle();


      await tester.enterText(find.byKey(const Key('quick_add_amount_field')), '100');
      await tester.pump();


      await tester.tap(find.byKey(const Key('quick_add_save_button')));
      await tester.pumpAndSettle();


      final txList = await db.select(db.transactions).get();
      expect(txList.length, 1);
      final tx = txList.first;
      expect(tx.accountId, 'acc-cash');
      expect(tx.amountMinor, 10000);
      expect(tx.type, 'expense');


      final cashAcc = await (db.select(db.accounts)..where((t) => t.id.equals('acc-cash'))).getSingle();
      expect(cashAcc.balanceMinor, 40000);


      final bankA = await (db.select(db.accounts)..where((t) => t.id.equals('acc-bank-a'))).getSingle();
      expect(bankA.balanceMinor, 200000);
    });

    testWidgets('2. Manually selected account records expense and debits selected bank account', (tester) async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          ledgerServiceProvider.overrideWithValue(ledger),
          activeProfileIdProvider.overrideWithValue('profile-1'),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container));
      await tester.pumpAndSettle();


      await tester.enterText(find.byKey(const Key('quick_add_amount_field')), '250');
      await tester.pump();


      await tester.tap(find.byKey(const Key('quick_add_account_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('HDFC Savings').last);
      await tester.pumpAndSettle();


      await tester.tap(find.byKey(const Key('quick_add_category_Groceries')));
      await tester.pump();


      await tester.tap(find.byKey(const Key('quick_add_save_button')));
      await tester.pumpAndSettle();


      final txList = await db.select(db.transactions).get();
      expect(txList.length, 1);
      final tx = txList.first;
      expect(tx.accountId, 'acc-bank-a');
      expect(tx.amountMinor, 25000);
      expect(tx.category, 'Groceries');
      expect(tx.type, 'expense');


      final bankA = await (db.select(db.accounts)..where((t) => t.id.equals('acc-bank-a'))).getSingle();
      expect(bankA.balanceMinor, 175000);

      final cashAcc = await (db.select(db.accounts)..where((t) => t.id.equals('acc-cash'))).getSingle();
      expect(cashAcc.balanceMinor, 50000);
    });

    testWidgets('3. Selecting "Cash Withdrawal" does NOT change transaction type if user selected Income or Expense', (tester) async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          ledgerServiceProvider.overrideWithValue(ledger),
          activeProfileIdProvider.overrideWithValue('profile-1'),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('quick_add_amount_field')), '50');
      await tester.pump();


      await tester.tap(find.byKey(const Key('quick_add_category_Cash Withdrawal')));
      await tester.pump();


      await tester.tap(find.byKey(const Key('quick_add_save_button')));
      await tester.pumpAndSettle();


      final txList = await db.select(db.transactions).get();
      expect(txList.length, 1);
      expect(txList.first.type, 'expense');
      expect(txList.first.category, 'Cash Withdrawal');
    });

    testWidgets('4. Bank-to-bank transfer decrements From account and increments To account', (tester) async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          ledgerServiceProvider.overrideWithValue(ledger),
          activeProfileIdProvider.overrideWithValue('profile-1'),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container));
      await tester.pumpAndSettle();


      await tester.tap(find.byKey(const Key('quick_add_type_transfer')));
      await tester.pumpAndSettle();


      await tester.enterText(find.byKey(const Key('quick_add_amount_field')), '300');
      await tester.pump();


      await tester.tap(find.byKey(const Key('quick_add_from_account_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('HDFC Savings').last);
      await tester.pumpAndSettle();


      await tester.tap(find.byKey(const Key('quick_add_to_account_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('ICICI Current').last);
      await tester.pumpAndSettle();


      await tester.tap(find.byKey(const Key('quick_add_save_button')));
      await tester.pumpAndSettle();


      final txList = await db.select(db.transactions).get();
      expect(txList.length, 1);
      final tx = txList.first;
      expect(tx.type, 'transfer');
      expect(tx.accountId, 'acc-bank-a');
      expect(tx.destinationAccountId, 'acc-bank-b');
      expect(tx.amountMinor, 30000);


      final bankA = await (db.select(db.accounts)..where((t) => t.id.equals('acc-bank-a'))).getSingle();
      final bankB = await (db.select(db.accounts)..where((t) => t.id.equals('acc-bank-b'))).getSingle();
      final cashAcc = await (db.select(db.accounts)..where((t) => t.id.equals('acc-cash'))).getSingle();

      expect(bankA.balanceMinor, 170000);
      expect(bankB.balanceMinor, 130000);
      expect(cashAcc.balanceMinor, 50000);
    });
  });
}
