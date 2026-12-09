import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/core/database/database.dart';
import 'package:fingrow/core/state/vault_state.dart';
import 'package:fingrow/core/sync/sync_dataset.dart';
import 'package:fingrow/core/sync/vault_sync_service.dart';

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return {for (final k in keys) k: _canonical(value[k])};
  }
  if (value is List) {
    final list = value.map(_canonical).toList();
    if (list.isNotEmpty && list.every((e) => e is Map && e.containsKey('id'))) {
      list.sort((a, b) => '${(a as Map)['id']}'.compareTo('${(b as Map)['id']}'));
    }
    return list;
  }
  return value;
}

void main() {
  group('Vault Sync 3-Way Accounting & Isolation Tests', () {
    test('Two devices starting at ₹1,000, offline ₹100 expenses each merge to ₹800 balance and 2 expenses', () {

      final baseline = <String, dynamic>{
        'formatVersion': 1,
        'collections': {
          'accounts': [
            {
              'id': 'acc_main',
              'profileId': 'prof_1',
              'name': 'Checking Account',
              'currency': 'INR',
              'balanceMinor': 100000,
            }
          ],
          'transactions': <Map<String, dynamic>>[],
        }
      };


      final deviceA = <String, dynamic>{
        'formatVersion': 1,
        'collections': {
          'accounts': [
            {
              'id': 'acc_main',
              'profileId': 'prof_1',
              'name': 'Checking Account',
              'currency': 'INR',
              'balanceMinor': 90000,
            }
          ],
          'transactions': [
            {
              'id': 'tx_a',
              'profileId': 'prof_1',
              'accountId': 'acc_main',
              'type': 'expense',
              'amountMinor': 10000,
              'category': 'Groceries',
            }
          ],
        }
      };


      final deviceB = <String, dynamic>{
        'formatVersion': 1,
        'collections': {
          'accounts': [
            {
              'id': 'acc_main',
              'profileId': 'prof_1',
              'name': 'Checking Account',
              'currency': 'INR',
              'balanceMinor': 90000,
            }
          ],
          'transactions': [
            {
              'id': 'tx_b',
              'profileId': 'prof_1',
              'accountId': 'acc_main',
              'type': 'expense',
              'amountMinor': 10000,
              'category': 'Dining',
            }
          ],
        }
      };


      final merged = mergeSyncDatasets(baseline, deviceA, deviceB);
      final collections = merged['collections'] as Map<String, dynamic>;

      final accounts = collections['accounts'] as List;
      final transactions = collections['transactions'] as List;

      expect(accounts.length, equals(1));
      final account = accounts.first as Map<String, dynamic>;


      expect(account['balanceMinor'], equals(80000), reason: 'Two ₹100 concurrent expenses must yield ₹800 balance (80000 minor), not ₹900');


      expect(transactions.length, equals(2));
      final txIds = transactions.map((t) => (t as Map<String, dynamic>)['id']).toSet();
      expect(txIds, containsAll(['tx_a', 'tx_b']));
    });

    test('Revision conflict retry does not duplicate applied changes', () {
      final baseline = <String, dynamic>{
        'formatVersion': 1,
        'collections': {
          'accounts': [
            {
              'id': 'acc_main',
              'profileId': 'prof_1',
              'name': 'Checking Account',
              'balanceMinor': 100000,
            }
          ],
          'transactions': <Map<String, dynamic>>[],
        }
      };

      final local = <String, dynamic>{
        'formatVersion': 1,
        'collections': {
          'accounts': [
            {
              'id': 'acc_main',
              'profileId': 'prof_1',
              'name': 'Checking Account',
              'balanceMinor': 90000,
            }
          ],
          'transactions': [
            {
              'id': 'tx_local',
              'profileId': 'prof_1',
              'accountId': 'acc_main',
              'type': 'expense',
              'amountMinor': 10000,
            }
          ],
        }
      };

      final mergedFirst = mergeSyncDatasets(baseline, local, null);

      final retryMerged = mergeSyncDatasets(mergedFirst, local, mergedFirst);
      final txs = (retryMerged['collections'] as Map<String, dynamic>)['transactions'] as List;
      expect(txs.length, equals(1));
    });

    test('Executes all shared vectors in ../backend/sync-test-vectors.json', () {
      final file = File('../backend/sync-test-vectors.json');
      expect(file.existsSync(), isTrue);
      final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final vectors = (raw['vectors'] as List).cast<Map<String, dynamic>>();
      expect(vectors, isNotEmpty);
      for (final vec in vectors) {
        final merged = mergeSyncDatasets(
          vec['baseline'] as Map<String, dynamic>?,
          vec['local'] as Map<String, dynamic>,
          vec['remote'] as Map<String, dynamic>?,
        );
        expect(
          jsonEncode(_canonical(merged)),
          equals(jsonEncode(_canonical(vec['expected']))),
          reason: 'Shared vector ${vec['name']} failed on Dart mergeSyncDatasets',
        );
      }
    });

    test('Default autoLockMinutes is 3 and schema supports investmentTransactions + syncTombstones', () async {
      final initial = VaultSessionState(lastActivityTime: DateTime.now());
      expect(initial.autoLockMinutes, equals(3));

      final db = AppDatabase.inMemory();
      try {
        expect(db.schemaVersion, greaterThanOrEqualTo(6));
        await VaultSyncService.recordTombstone(
          db,
          profileId: 'prof_1',
          collectionName: 'documents',
          recordId: 'doc_1',
        );
        final rows = await db.select(db.syncTombstones).get();
        expect(rows.length, equals(1));
        expect(rows.first.recordId, equals('doc_1'));
      } finally {
        await db.close();
      }
    });

    test('Importing Desktop-shaped snapshot succeeds without SqliteException', () async {
      final db = AppDatabase.inMemory();
      try {
        final desktopDataset = <String, dynamic>{
          'formatVersion': 1,
          'collections': {
            'users': [
              {'id': 'user_1', 'email': 'u@example.com', 'fullName': 'Test User'},
            ],
            'profiles': [
              {'id': 'prof_1', 'userId': 'user_1', 'name': 'Personal', 'kind': 'personal'},
            ],
            'accounts': [
              {
                'id': 'acc_1',
                'profileId': 'prof_1',
                'name': 'Main Bank',
                'institution': 'HDFC',
                'type': 'credit-card',
                'balanceMinor': 500000,
              },
            ],
            'cards': [
              {
                'id': 'card_1',
                'profileId': 'prof_1',
                'name': null,
                'nickname': 'Millennia',
                'kind': 'prepaid',
                'network': 'visa',
                'colorHex': null,
              },
            ],
            'splitGroups': [
              {
                'id': 'grp_1',
                'profileId': 'prof_1',
                'name': 'Trip',
                'members': [
                  {'name': 'A'},
                  {'name': 'B'},
                ],
              },
            ],
            'splitExpenses': [
              {
                'id': 'exp_1',
                'groupId': 'grp_1',
                'title': 'Hotel',
                'amountMinor': 20000,
                'paidBy': 'A',
                'date': '2026-01-10T10:00:00Z',
              },
            ],
            'valuationSnapshots': [
              {
                'id': 'val_1',
                'profileId': 'prof_1',
                'totalValueMinor': 900000,
                'recordedAt': '2026-01-15T12:00:00Z',
                'note': 'Monthly snapshot',
              },
            ],
            'investments': [
              {
                'id': 'inv_1',
                'profile': 'prof_1',
                'symbol': 'INFY',
                'name': null,
                'assetType': 'Stock',
                'quantity': 10,
                'avgPriceMinor': 150000,
                'currentPriceMinor': 160000,
                'hidden': false,
              },
            ],
            'investmentTransactions': [
              {
                'id': 'itx_1',
                'profile': 'prof_1',
                'holdingId': 'inv_1',
                'symbol': 'INFY',
                'assetType': 'Stock',
                'action': 'buy',
                'quantity': 10,
                'priceMinor': 150000,
                'occurredAt': '2026-01-01T00:00:00Z',
                'note': 'Initial purchase',
              },
            ],
          },
        };


        await VaultSyncService.importSnapshotForTesting(
          db,
          '00000000000000000000000000000000',
          'prof_1',
          desktopDataset,
        );
        await VaultSyncService.importSnapshotForTesting(
          db,
          '00000000000000000000000000000000',
          'prof_1',
          desktopDataset,
        );

        expect((await db.select(db.accounts).get()).single.type, 'credit');
        expect((await db.select(db.cards).get()).single.kind, 'loyalty');
        expect((await db.select(db.splitExpenses).get()).single.paidByName, 'A');
        expect(
          (await db.select(db.valuationSnapshots).get()).single.portfolioValueMinor,
          900000,
        );
        expect(
          (await db.select(db.investmentHoldings).get()).single.averagePriceMinor,
          150000,
        );
        expect(
          (await db.select(db.investmentTransactions).get()).single.notes,
          'Initial purchase',
        );
      } finally {
        await db.close();
      }
    });
  });
}
