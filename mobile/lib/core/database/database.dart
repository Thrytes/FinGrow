import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Profiles,
    Accounts,
    Cards,
    Transactions,
    Plans,
    Goals,
    SplitGroups,
    SplitExpenses,
    Documents,
    Subscriptions,
    Emis,
    PreferencesTable,
    NotificationCandidates,
    ValuationSnapshots,
    InvestmentHoldings,
    InvestmentTransactions,
    SyncTombstones,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.encrypted({required String databaseKey})
    : super(_openConnection(databaseKey));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _addColumnIfMissing(m, preferencesTable, preferencesTable.localInsights);
        await _addColumnIfMissing(m, preferencesTable, preferencesTable.ambientLight);
        await m.createTable(valuationSnapshots);
      }
      if (from < 3) await m.createTable(investmentHoldings);
      if (from < 4) {
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.name);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.exchange);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.currency);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.folioNumber);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.schemeCode);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.priceSource);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.investmentMode);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.sipAmountMinor);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.updatedAt);
        await m.createTable(investmentTransactions);
        await m.createTable(syncTombstones);
      } else if (from < 5) {
        await _addColumnIfMissing(m, investmentTransactions, investmentTransactions.currency);
      }
      if (from < 6) {
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.stepUpPct);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.sipDay);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.sipStartDate);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.purchaseDate);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.goldPurity);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.hidden);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.couponRatePct);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.payoutMode);
        await _addColumnIfMissing(m, investmentHoldings, investmentHoldings.maturityAt);
      }
    },
  );


  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final rows = await m.database
        .customSelect('PRAGMA table_info("${table.actualTableName}")')
        .get();
    final exists = rows.any((row) => row.data['name'] == column.name);
    if (!exists) await m.addColumn(table, column);
  }

  static LazyDatabase _openConnection(String databaseKey) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(databaseKey)) {
      throw ArgumentError('Database key must be a 256-bit lowercase hex key.');
    }

    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'fingrow.sqlite'));
      await _migratePlaintextDatabase(file, databaseKey);
      return NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          if (rawDb.select('PRAGMA cipher;').isEmpty) {
            throw StateError('Encrypted SQLite support is not available.');
          }
          rawDb.execute("PRAGMA cipher = 'sqlcipher';");
          rawDb.execute("PRAGMA key = '$databaseKey';");

          rawDb.select('SELECT count(*) FROM sqlite_master;');
        },
      );
    });
  }


  static Future<void> _migratePlaintextDatabase(
    File databaseFile,
    String key,
  ) async {
    if (!await databaseFile.exists() || await databaseFile.length() == 0) {
      return;
    }

    dynamic probe;
    var isPlaintext = false;
    try {
      probe = sqlite3.sqlite3.open(databaseFile.path);
      probe.select('SELECT count(*) FROM sqlite_master;');
      isPlaintext = true;
    } catch (_) {

    } finally {
      probe?.close();
    }
    if (!isPlaintext) return;

    final temporaryFile = File(
      '${databaseFile.path}.${DateTime.now().microsecondsSinceEpoch}.encrypted.tmp',
    );
    final plaintextCopy = File(
      '${databaseFile.path}.${DateTime.now().microsecondsSinceEpoch}.plaintext.bak',
    );
    final escapedPath = temporaryFile.path.replaceAll("'", "''");
    final plaintextDb = sqlite3.sqlite3.open(databaseFile.path);
    try {
      plaintextDb.execute("VACUUM INTO '$escapedPath';");
    } finally {
      plaintextDb.close();
    }

    try {
      final encryptedDb = sqlite3.sqlite3.open(temporaryFile.path);
      try {
        encryptedDb.execute("PRAGMA cipher = 'sqlcipher';");
        encryptedDb.execute("PRAGMA rekey = '$key';");
        encryptedDb.select('SELECT count(*) FROM sqlite_master;');
      } finally {
        encryptedDb.close();
      }

      await databaseFile.rename(plaintextCopy.path);
      try {
        await temporaryFile.rename(databaseFile.path);
        await plaintextCopy.delete();
      } catch (_) {
        if (await databaseFile.exists()) await databaseFile.delete();
        if (await plaintextCopy.exists()) {
          await plaintextCopy.rename(databaseFile.path);
        }
        rethrow;
      }
    } catch (_) {
      if (await temporaryFile.exists()) await temporaryFile.delete();
      rethrow;
    }
  }


  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }


  static Future<void> deleteLocalDatabaseFiles() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    for (final suffix in const ['', '-wal', '-shm']) {
      final file = File(p.join(dbFolder.path, 'fingrow.sqlite$suffix'));
      if (await file.exists()) {
        await file.delete();
      }
    }
    final docsDir = Directory(p.join(dbFolder.path, 'vault', 'documents'));
    if (await docsDir.exists()) {
      await docsDir.delete(recursive: true);
    }
  }
}
