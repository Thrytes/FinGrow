import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../encryption/document_vault_service.dart';
import '../money/money.dart';
import '../money/portfolio_assessment.dart';
import '../state/vault_state.dart';
import '../sync/backend_client.dart';
import '../sync/backend_sync_credentials.dart';
import 'database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final databaseAccess = ref.watch(
    vaultSessionProvider.select(
      (session) =>
          (isUnlocked: session.isUnlocked, databaseKey: session.databaseKey),
    ),
  );
  final key = databaseAccess.databaseKey;
  if (!databaseAccess.isUnlocked || key == null) {
    throw StateError('The local vault is locked.');
  }
  final db = AppDatabase.encrypted(databaseKey: key);
  ref.onDispose(db.close);
  return db;
});


final activeProfileIdProvider = Provider<String?>((ref) {
  return ref.watch(
    vaultSessionProvider.select((session) => session.activeProfileId),
  );
});

class VaultPreferencesService {
  VaultPreferencesService(this._db);
  final AppDatabase _db;

  Future<void> update({
    required String profileId,
    int? autoLockMinutes,
    String? currency,
    bool? privacyMode,
    bool? notificationsEnabled,
    String? density,
    bool? localInsights,
    bool? ambientLight,
  }) async {
    if (autoLockMinutes != null && ![1, 3, 5, 10, 30].contains(autoLockMinutes)) {
      return;
    }
    final preference = await (_db.select(
      _db.preferencesTable,
    )..where((row) => row.activeProfileId.equals(profileId))).getSingleOrNull();
    if (preference == null) {
      await _db
          .into(_db.preferencesTable)
          .insert(
            PreferencesTableCompanion.insert(
              id: const Uuid().v4(),
              activeProfileId: profileId,
              autoLockMinutes: drift.Value('${autoLockMinutes ?? 3}'),
              privacyMode: drift.Value(privacyMode ?? false),
              currency: drift.Value(currency ?? 'INR'),
              notificationsEnabled: drift.Value(notificationsEnabled ?? true),
              density: drift.Value(density ?? 'comfortable'),
              localInsights: drift.Value(localInsights ?? false),
              ambientLight: drift.Value(ambientLight ?? true),
            ),
          );
      return;
    }
    await (_db.update(
      _db.preferencesTable,
    )..where((row) => row.id.equals(preference.id))).write(
      PreferencesTableCompanion(
        autoLockMinutes: autoLockMinutes == null
            ? const drift.Value.absent()
            : drift.Value('$autoLockMinutes'),
        currency: drift.Value.absentIfNull(currency),
        privacyMode: privacyMode == null
            ? const drift.Value.absent()
            : drift.Value(privacyMode),
        notificationsEnabled: notificationsEnabled == null
            ? const drift.Value.absent()
            : drift.Value(notificationsEnabled),
        density: density == null
            ? const drift.Value.absent()
            : drift.Value(density),
        localInsights: localInsights == null
            ? const drift.Value.absent()
            : drift.Value(localInsights),
        ambientLight: ambientLight == null
            ? const drift.Value.absent()
            : drift.Value(ambientLight),
      ),
    );
  }
}

final vaultPreferencesServiceProvider = Provider<VaultPreferencesService>((
  ref,
) {
  return VaultPreferencesService(ref.watch(databaseProvider));
});


final accountsStreamProvider = StreamProvider<List<Account>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  final query = db.select(db.accounts)
    ..where((tbl) => tbl.isArchived.equals(false));
  if (profileId != null) {
    query.where((tbl) => tbl.profileId.equals(profileId));
  }
  return query.watch();
});

final archivedAccountsStreamProvider = StreamProvider<List<Account>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  final query = db.select(db.accounts)
    ..where((tbl) => tbl.isArchived.equals(true));
  if (profileId != null) {
    query.where((tbl) => tbl.profileId.equals(profileId));
  }
  return query.watch();
});


final cardsStreamProvider = StreamProvider<List<Card>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.cards).watch();
  }
  return (db.select(
    db.cards,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final transactionsStreamProvider = StreamProvider<List<Transaction>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  final query = db.select(db.transactions)
    ..orderBy([(tbl) => drift.OrderingTerm.desc(tbl.occurredAt)]);
  if (profileId != null) {
    query.where((tbl) => tbl.profileId.equals(profileId));
  }
  return query.watch();
});


final recentTransactionsStreamProvider = StreamProvider<List<Transaction>>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  final query = db.select(db.transactions)
    ..orderBy([(tbl) => drift.OrderingTerm.desc(tbl.occurredAt)])
    ..limit(5);
  if (profileId != null) {
    query.where((tbl) => tbl.profileId.equals(profileId));
  }
  return query.watch();
});


final plansStreamProvider = StreamProvider<List<Plan>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.plans).watch();
  }
  return (db.select(
    db.plans,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final goalsStreamProvider = StreamProvider<List<Goal>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.goals).watch();
  }
  return (db.select(
    db.goals,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final splitGroupsStreamProvider = StreamProvider<List<SplitGroup>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.splitGroups).watch();
  }
  return (db.select(
    db.splitGroups,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final splitExpensesStreamProvider =
    StreamProvider.family<List<SplitExpense>, String>((ref, groupId) {
      final db = ref.watch(databaseProvider);
      return (db.select(db.splitExpenses)
            ..where((tbl) => tbl.groupId.equals(groupId))
            ..orderBy([(tbl) => drift.OrderingTerm.desc(tbl.occurredAt)]))
          .watch();
    });


final documentsStreamProvider = StreamProvider<List<Document>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.documents).watch();
  }
  return (db.select(
    db.documents,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final subscriptionsStreamProvider = StreamProvider<List<Subscription>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.subscriptions).watch();
  }
  return (db.select(
    db.subscriptions,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final emisStreamProvider = StreamProvider<List<Emi>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) {
    return db.select(db.emis).watch();
  }
  return (db.select(
    db.emis,
  )..where((tbl) => tbl.profileId.equals(profileId))).watch();
});


final notificationCandidatesStreamProvider =
    StreamProvider<List<NotificationCandidate>>((ref) {
      final db = ref.watch(databaseProvider);
      return (db.select(db.notificationCandidates)
            ..where((tbl) => tbl.status.equals('pending'))
            ..orderBy([(tbl) => drift.OrderingTerm.desc(tbl.postTime)]))
          .watch();
    });


final netWorthProvider = Provider<AsyncValue<Money>>((ref) {
  final accountsAsync = ref.watch(accountsStreamProvider);
  final cardsAsync = ref.watch(cardsStreamProvider);
  final emisAsync = ref.watch(emisStreamProvider);
  final preferencesAsync = ref.watch(preferencesStreamProvider);

  if (accountsAsync.isLoading || cardsAsync.isLoading || emisAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (accountsAsync.hasError) {
    return AsyncValue.error(accountsAsync.error!, accountsAsync.stackTrace!);
  }
  if (cardsAsync.hasError) {
    return AsyncValue.error(cardsAsync.error!, cardsAsync.stackTrace!);
  }
  if (emisAsync.hasError) {
    return AsyncValue.error(emisAsync.error!, emisAsync.stackTrace!);
  }

  final profileCurrency = preferencesAsync.value?.currency ?? 'INR';
  final accounts = accountsAsync.value ?? [];
  final cards = cardsAsync.value ?? [];
  final emis = emisAsync.value ?? [];

  int totalAssetsMinor = 0;
  int totalLiabilitiesMinor = 0;

  for (final acc in accounts) {
    if (acc.balanceMinor >= 0) {
      totalAssetsMinor += acc.balanceMinor;
    } else {
      totalLiabilitiesMinor += acc.balanceMinor.abs();
    }
  }

  for (final card in cards) {
    if (card.kind == 'credit') {
      totalLiabilitiesMinor += card.outstandingMinor;
    }
  }

  for (final emi in emis) {
    totalLiabilitiesMinor += emi.outstandingMinor;
  }

  return AsyncValue.data(
    Money(
      totalAssetsMinor - totalLiabilitiesMinor,
      currency: profileCurrency,
    ),
  );
});


final safeToSpendProvider = Provider<AsyncValue<Money>>((ref) {
  final accountsAsync = ref.watch(accountsStreamProvider);
  final cardsAsync = ref.watch(cardsStreamProvider);
  final subscriptionsAsync = ref.watch(subscriptionsStreamProvider);
  final emisAsync = ref.watch(emisStreamProvider);
  final preferencesAsync = ref.watch(preferencesStreamProvider);

  if (accountsAsync.isLoading ||
      cardsAsync.isLoading ||
      subscriptionsAsync.isLoading ||
      emisAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (accountsAsync.hasError) {
    return AsyncValue.error(accountsAsync.error!, accountsAsync.stackTrace!);
  }
  if (cardsAsync.hasError) {
    return AsyncValue.error(cardsAsync.error!, cardsAsync.stackTrace!);
  }
  if (subscriptionsAsync.hasError) {
    return AsyncValue.error(
      subscriptionsAsync.error!,
      subscriptionsAsync.stackTrace!,
    );
  }
  if (emisAsync.hasError) {
    return AsyncValue.error(emisAsync.error!, emisAsync.stackTrace!);
  }

  final profileCurrency = preferencesAsync.value?.currency ?? 'INR';
  final accounts = accountsAsync.value ?? [];
  final cards = cardsAsync.value ?? [];
  final subscriptions = subscriptionsAsync.value ?? [];
  final emis = emisAsync.value ?? [];

  int liquidMinor = 0;
  for (final acc in accounts) {
    if (acc.type == 'bank' || acc.type == 'cash') {
      liquidMinor += acc.balanceMinor;
    }
  }

  int cardLiabilitiesMinor = 0;
  for (final card in cards) {
    if (card.kind == 'credit') {
      cardLiabilitiesMinor += card.outstandingMinor;
    }
  }

  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  final end = start.add(const Duration(days: 30));
  int committedBillsMinor = 0;
  for (final sub in subscriptions) {
    final renewal = sub.nextRenewalAt;
    if (renewal != null) {
      final dueDate = DateTime(renewal.year, renewal.month, renewal.day);
      if (!dueDate.isBefore(start) && !dueDate.isAfter(end)) {
        committedBillsMinor += sub.amountMinor;
      }
    } else if (sub.frequency == 'yearly') {
      committedBillsMinor += sub.amountMinor ~/ 12;
    } else {
      committedBillsMinor += sub.amountMinor;
    }
  }
  for (final emi in emis) {
    final dueDate = DateTime(
      emi.nextDueAt.year,
      emi.nextDueAt.month,
      emi.nextDueAt.day,
    );
    if (!dueDate.isBefore(start) && !dueDate.isAfter(end)) {
      committedBillsMinor += emi.monthlyEmiMinor;
    }
  }

  final safeMinor = liquidMinor - cardLiabilitiesMinor - committedBillsMinor;
  return AsyncValue.data(
    Money(
      safeMinor > 0 ? safeMinor : 0,
      currency: profileCurrency,
    ),
  );
});


class LedgerService {
  LedgerService(this._db);
  final AppDatabase _db;


  Future<void> recordExpense({
    required String profileId,
    required String accountId,
    required int amountMinor,
    required String category,
    String? merchant,
    String? notes,
    DateTime? occurredAt,
    String source = 'manual',
  }) async {
    _requirePositiveAmount(amountMinor);
    final txTime = occurredAt ?? DateTime.now();
    await _db.transaction(() async {
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: const Uuid().v4(),
              profileId: profileId,
              accountId: accountId,
              type: 'expense',
              amountMinor: amountMinor,
              category: category,
              merchant: drift.Value(merchant),
              notes: drift.Value(notes),
              occurredAt: txTime,
              source: drift.Value(source),
            ),
          );


      final acc = await (_db.select(
        _db.accounts,
      )..where((tbl) => tbl.id.equals(accountId))).getSingleOrNull();
      if (acc != null) {
        await (_db.update(
          _db.accounts,
        )..where((tbl) => tbl.id.equals(accountId))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(acc.balanceMinor - amountMinor),
          ),
        );
      }
    });
  }


  Future<void> recordIncome({
    required String profileId,
    required String accountId,
    required int amountMinor,
    required String category,
    String? merchant,
    String? notes,
    DateTime? occurredAt,
    String source = 'manual',
  }) async {
    _requirePositiveAmount(amountMinor);
    final txTime = occurredAt ?? DateTime.now();
    await _db.transaction(() async {
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: const Uuid().v4(),
              profileId: profileId,
              accountId: accountId,
              type: 'income',
              amountMinor: amountMinor,
              category: category,
              merchant: drift.Value(merchant),
              notes: drift.Value(notes),
              occurredAt: txTime,
              source: drift.Value(source),
            ),
          );


      final acc = await (_db.select(
        _db.accounts,
      )..where((tbl) => tbl.id.equals(accountId))).getSingleOrNull();
      if (acc != null) {
        await (_db.update(
          _db.accounts,
        )..where((tbl) => tbl.id.equals(accountId))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(acc.balanceMinor + amountMinor),
          ),
        );
      }
    });
  }


  Future<void> recordTransfer({
    required String profileId,
    required String fromAccountId,
    required String toAccountId,
    required int amountMinor,
    String? notes,
    DateTime? occurredAt,
    String source = 'transfer',
  }) async {
    _requirePositiveAmount(amountMinor);
    if (fromAccountId == toAccountId) {
      throw ArgumentError('Transfer accounts must be different.');
    }
    final txTime = occurredAt ?? DateTime.now();
    await _db.transaction(() async {
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: const Uuid().v4(),
              profileId: profileId,
              accountId: fromAccountId,
              destinationAccountId: drift.Value(toAccountId),
              type: 'transfer',
              amountMinor: amountMinor,
              category: 'Transfer',
              notes: drift.Value(notes),
              occurredAt: txTime,
              source: drift.Value(source),
            ),
          );


      final fromAcc = await (_db.select(
        _db.accounts,
      )..where((tbl) => tbl.id.equals(fromAccountId))).getSingleOrNull();
      if (fromAcc != null) {
        await (_db.update(
          _db.accounts,
        )..where((tbl) => tbl.id.equals(fromAccountId))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(fromAcc.balanceMinor - amountMinor),
          ),
        );
      }


      final toAcc = await (_db.select(
        _db.accounts,
      )..where((tbl) => tbl.id.equals(toAccountId))).getSingleOrNull();
      if (toAcc != null) {
        await (_db.update(
          _db.accounts,
        )..where((tbl) => tbl.id.equals(toAccountId))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(toAcc.balanceMinor + amountMinor),
          ),
        );
      }
    });
  }


  Future<void> recordCardPayment({
    required String profileId,
    required String bankAccountId,
    required String cardId,
    required int amountMinor,
    DateTime? occurredAt,
  }) async {
    _requirePositiveAmount(amountMinor);
    final txTime = occurredAt ?? DateTime.now();
    await _db.transaction(() async {
      final card = await (_db.select(
        _db.cards,
      )..where((tbl) => tbl.id.equals(cardId))).getSingleOrNull();
      if (card == null) {
        throw StateError('The selected card could not be found.');
      }
      if (amountMinor > card.outstandingMinor) {
        throw ArgumentError(
          'Payment cannot exceed the outstanding card balance.',
        );
      }
      final cardName = card.name;


      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: const Uuid().v4(),
              profileId: profileId,
              accountId: bankAccountId,
              type: 'transfer',
              amountMinor: amountMinor,
              category: 'Credit Card Payment',
              merchant: drift.Value(cardName),
              notes: const drift.Value('Credit card liability payment.'),
              occurredAt: txTime,
              source: const drift.Value('payment'),
            ),
          );


      final bank = await (_db.select(
        _db.accounts,
      )..where((tbl) => tbl.id.equals(bankAccountId))).getSingleOrNull();
      if (bank != null) {
        await (_db.update(
          _db.accounts,
        )..where((tbl) => tbl.id.equals(bankAccountId))).write(
          AccountsCompanion(
            balanceMinor: drift.Value(bank.balanceMinor - amountMinor),
          ),
        );
      }


      final newOutstanding = card.outstandingMinor - amountMinor;
      await (_db.update(_db.cards)..where((tbl) => tbl.id.equals(cardId)))
          .write(CardsCompanion(outstandingMinor: drift.Value(newOutstanding)));
    });
  }


  Future<void> reconcileCash({
    required String profileId,
    required String accountId,
    required int countedMinor,
    required String reason,
  }) async {
    if (countedMinor < 0) {
      throw ArgumentError('Counted cash cannot be negative.');
    }
    await _db.transaction(() async {
      final cashAcc = await (_db.select(
        _db.accounts,
      )..where((tbl) => tbl.id.equals(accountId))).getSingleOrNull();
      if (cashAcc == null) return;

      final variance = countedMinor - cashAcc.balanceMinor;
      if (variance != 0) {
        final isShortage = variance < 0;
        await _db
            .into(_db.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: const Uuid().v4(),
                profileId: profileId,
                accountId: accountId,
                type: isShortage ? 'expense' : 'income',
                amountMinor: variance.abs(),
                category: 'Adjustment',
                notes: drift.Value('Cash Reconciliation: $reason'),
                occurredAt: DateTime.now(),
                source: const drift.Value('reconciliation'),
              ),
            );
      }


      await (_db.update(_db.accounts)..where((tbl) => tbl.id.equals(accountId)))
          .write(AccountsCompanion(balanceMinor: drift.Value(countedMinor)));
    });
  }


  Future<void> addCard({
    String? id,
    required String profileId,
    required String name,
    required String kind,
    String? lastFour,
    int limitMinor = 0,
    int outstandingMinor = 0,
    DateTime? paymentDueAt,
    String colorHex = '#1262F5',
    String cardNetwork = 'VISA',
  }) async {
    await _db
        .into(_db.cards)
        .insert(
          CardsCompanion.insert(
            id: id ?? const Uuid().v4(),
            profileId: profileId,
            name: name,
            kind: kind,
            lastFour: drift.Value(lastFour),
            limitMinor: drift.Value(limitMinor),
            outstandingMinor: drift.Value(outstandingMinor),
            paymentDueAt: drift.Value(paymentDueAt),
            colorHex: drift.Value(colorHex),
            cardNetwork: drift.Value(cardNetwork),
          ),
        );
  }

  Future<void> addSubscription({
    required String profileId,
    required String merchant,
    required int amountMinor,
    required String frequency,
    DateTime? nextRenewalAt,
  }) async {
    if (merchant.trim().isEmpty || amountMinor <= 0) {
      throw ArgumentError('Enter a name and an amount above zero.');
    }
    if (frequency != 'monthly' && frequency != 'yearly') {
      throw ArgumentError('Choose a monthly or yearly schedule.');
    }
    await _db
        .into(_db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: const Uuid().v4(),
            profileId: profileId,
            merchant: merchant.trim(),
            amountMinor: amountMinor,
            frequency: drift.Value(frequency),
            nextRenewalAt: drift.Value(nextRenewalAt),
          ),
        );
  }

  Future<void> addEmi({
    required String profileId,
    required String name,
    required int principalMinor,
    required int outstandingMinor,
    required int annualInterestBps,
    required int monthlyEmiMinor,
    required DateTime nextDueAt,
  }) async {
    if (name.trim().isEmpty ||
        principalMinor <= 0 ||
        outstandingMinor < 0 ||
        outstandingMinor > principalMinor ||
        annualInterestBps < 0 ||
        monthlyEmiMinor <= 0) {
      throw ArgumentError('Check the loan details and amounts.');
    }
    await _db
        .into(_db.emis)
        .insert(
          EmisCompanion.insert(
            id: const Uuid().v4(),
            profileId: profileId,
            name: name.trim(),
            principalMinor: principalMinor,
            outstandingMinor: outstandingMinor,
            annualInterestBps: annualInterestBps,
            monthlyEmiMinor: monthlyEmiMinor,
            nextDueAt: nextDueAt,
          ),
        );
  }

  Future<void> deleteSubscription(String id) async {
    await (_db.delete(
      _db.subscriptions,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<void> deleteEmi(String id) async {
    await (_db.delete(_db.emis)..where((row) => row.id.equals(id))).go();
  }


  Future<void> addGoal({
    required String profileId,
    required String title,
    required int targetAmountMinor,
    int currentSavedMinor = 0,
    required DateTime targetDate,
    int monthlyContributionMinor = 0,
    String iconName = 'flag',
  }) async {
    if (targetAmountMinor <= 0 ||
        currentSavedMinor < 0 ||
        monthlyContributionMinor < 0) {
      throw ArgumentError(
        'Goal amounts must be non-negative, with a target above zero.',
      );
    }
    await _db
        .into(_db.goals)
        .insert(
          GoalsCompanion.insert(
            id: const Uuid().v4(),
            profileId: profileId,
            title: title,
            targetAmountMinor: targetAmountMinor,
            currentSavedMinor: drift.Value(currentSavedMinor),
            targetDate: targetDate,
            monthlyContributionMinor: drift.Value(monthlyContributionMinor),
            iconName: drift.Value(iconName),
          ),
        );
  }


  Future<void> confirmCandidate({
    required String candidateId,
    required String profileId,
    required String accountId,
    required int amountMinor,
    required String type,
    required String category,
    String? merchant,
  }) async {
    _requirePositiveAmount(amountMinor);
    if (type != 'expense' && type != 'income') {
      throw ArgumentError(
        'Captured transaction type must be income or expense.',
      );
    }
    await _db.transaction(() async {

      final candidate = await (_db.select(_db.notificationCandidates)
            ..where((tbl) => tbl.id.equals(candidateId)))
          .getSingleOrNull();

      if (candidate == null || candidate.status == 'confirmed') {

        return;
      }


      await (_db.update(
        _db.notificationCandidates,
      )..where((tbl) => tbl.id.equals(candidateId))).write(
        const NotificationCandidatesCompanion(status: drift.Value('confirmed')),
      );


      if (type == 'expense') {
        await recordExpense(
          profileId: profileId,
          accountId: accountId,
          amountMinor: amountMinor,
          category: category,
          merchant: merchant,
          source: 'notification',
        );
      } else {
        await recordIncome(
          profileId: profileId,
          accountId: accountId,
          amountMinor: amountMinor,
          category: category,
          merchant: merchant,
          source: 'notification',
        );
      }
    });
  }


  Future<void> dismissCandidate(String candidateId) async {
    await (_db.update(
      _db.notificationCandidates,
    )..where((tbl) => tbl.id.equals(candidateId))).write(
      const NotificationCandidatesCompanion(status: drift.Value('dismissed')),
    );
  }


  Future<void> recordValuationSnapshot({
    required String profileId,
    required DateTime date,
    required int portfolioValueMinor,
    int netFlowMinor = 0,
  }) async {
    await _db.into(_db.valuationSnapshots).insert(
      ValuationSnapshotsCompanion.insert(
        id: const Uuid().v4(),
        profileId: profileId,
        date: date,
        portfolioValueMinor: portfolioValueMinor,
        netFlowMinor: drift.Value(netFlowMinor),
      ),
    );
  }


  Future<void> addAccount({
    required String profileId,
    required String name,
    required String type,
    required String institution,
    required int balanceMinor,
    String currency = 'INR',
  }) async {
    await _db.into(_db.accounts).insert(
      AccountsCompanion.insert(
        id: const Uuid().v4(),
        profileId: profileId,
        name: name,
        type: type,
        institution: institution,
        balanceMinor: drift.Value(balanceMinor),
        currency: drift.Value(currency),
      ),
    );
  }


  Future<void> updateAccount({
    required String accountId,
    required String name,
    required String institution,
    bool? isArchived,
  }) async {
    await (_db.update(_db.accounts)..where((tbl) => tbl.id.equals(accountId))).write(
      AccountsCompanion(
        name: drift.Value(name),
        institution: drift.Value(institution),
        isArchived: isArchived == null ? const drift.Value.absent() : drift.Value(isArchived),
      ),
    );
  }


  Future<String> saveDocument({
    required String profileId,
    required String title,
    required String category,
    required String mimeType,
    required Uint8List data,
    required String databaseKey,
    DateTime? renewalAt,
    String extractedSummary = '',
  }) async {
    final docId = const Uuid().v4();
    final encryptedFile = await DocumentVaultService.encryptAndStore(
      clearBytes: data,
      documentId: docId,
      profileId: profileId,
      databaseKey: databaseKey,
    );
    await _db.into(_db.documents).insert(
      DocumentsCompanion.insert(
        id: docId,
        profileId: profileId,
        title: title,
        category: category,
        fileName: p.basename(encryptedFile.path),
        fileSize: data.length,
        mimeType: mimeType,
        encryptedFilePath: encryptedFile.path,
        renewalAt: drift.Value(renewalAt),
      ),
    );


    final creds = await BackendSyncCredentials.read();
    if (creds != null && creds.profileId == profileId) {
      Future<void>(() async {
        try {
          final envelope = await FinGrowBackendClient.encryptEnvelope(
            payload: {
              'id': docId,
              'title': title,
              'category': category,
              'fileName': p.basename(encryptedFile.path),
              'mimeType': mimeType,
              'fileData': base64Encode(data),
              'extractedSummary': extractedSummary,
            },
            syncKeyHex: creds.syncKey,
            profileId: creds.profileId,
          );
          await FinGrowBackendClient.uploadEncryptedProfileDocument(
            token: creds.accessToken,
            profileId: creds.profileId,
            id: docId,
            title: title,
            category: category,
            fileName: p.basename(encryptedFile.path),
            mimeType: mimeType,
            fileSize: data.length,
            encryptedEnvelope: envelope,
          );
        } catch (_) {

        }
      });
    }
    return docId;
  }


  Future<void> syncAndPruneDocuments({
    required String profileId,
    required String databaseKey,
  }) async {
    final creds = await BackendSyncCredentials.read();
    if (creds == null || creds.profileId != profileId) return;

    final remoteDocs = await FinGrowBackendClient.listProfileDocuments(
      token: creds.accessToken,
      profileId: creds.profileId,
    );
    final remoteIds = remoteDocs.map((d) => d['id']?.toString()).whereType<String>().toSet();
    final localDocs = await (_db.select(_db.documents)
          ..where((t) => t.profileId.equals(profileId)))
        .get();
    final localIds = localDocs.map((d) => d.id).toSet();


    for (final meta in remoteDocs) {
      final id = meta['id']?.toString();
      if (id == null || localIds.contains(id)) continue;
      final full = await FinGrowBackendClient.downloadProfileDocument(
        token: creds.accessToken,
        profileId: creds.profileId,
        docId: id,
      );
      if (full == null) continue;
      Uint8List? bytes;
      if (full['encryptedEnvelope'] is Map) {
        final decrypted = await FinGrowBackendClient.decryptEnvelope(
          envelope: Map<String, dynamic>.from(full['encryptedEnvelope'] as Map),
          syncKeyHex: creds.syncKey,
          profileId: creds.profileId,
        );
        final b64 = decrypted['fileData']?.toString() ?? '';
        if (b64.isNotEmpty) bytes = Uint8List.fromList(base64Decode(b64));
      } else {
        final b64 = (full['base64Content'] ?? full['contentBase64'] ?? '').toString();
        if (b64.isNotEmpty) bytes = Uint8List.fromList(base64Decode(b64));
      }
      if (bytes == null || bytes.isEmpty) continue;
      final file = await DocumentVaultService.encryptAndStore(
        clearBytes: bytes,
        documentId: id,
        profileId: profileId,
        databaseKey: databaseKey,
      );
      await _db.into(_db.documents).insert(
        DocumentsCompanion.insert(
          id: id,
          profileId: profileId,
          title: full['title']?.toString() ?? 'Document',
          category: full['category']?.toString() ?? 'other',
          fileName: full['fileName']?.toString() ?? 'document',
          fileSize: bytes.length,
          mimeType: full['mimeType']?.toString() ?? 'application/octet-stream',
          encryptedFilePath: file.path,
        ),
      );
    }


    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    for (final doc in localDocs) {
      if (doc.createdAt.isBefore(sevenDaysAgo) && remoteIds.contains(doc.id)) {
        try {
          await DocumentVaultService.delete(doc.encryptedFilePath);
        } catch (_) {}
      }
    }
  }


  Future<void> saveFinancialPlan({
    required String profileId,
    required String name,
    required int currentAge,
    required int retirementAge,
    required int monthlyExpenseMinor,
    required int monthlyInvestmentMinor,
    required double annualReturnRate,
    required double inflationRate,
    required double withdrawalRate,
    required int currentInvestmentMinor,
  }) async {
    final existing = await (_db.select(_db.plans)..where((tbl) => tbl.profileId.equals(profileId))).get();
    if (existing.isNotEmpty) {
      final p = existing.first;
      await (_db.update(_db.plans)..where((tbl) => tbl.id.equals(p.id))).write(
        PlansCompanion(
          name: drift.Value(name),
          currentAge: drift.Value(currentAge),
          retirementAge: drift.Value(retirementAge),
          monthlyExpenseMinor: drift.Value(monthlyExpenseMinor),
          monthlyInvestmentMinor: drift.Value(monthlyInvestmentMinor),
          annualReturnRate: drift.Value(annualReturnRate),
          inflationRate: drift.Value(inflationRate),
          withdrawalRate: drift.Value(withdrawalRate),
          currentInvestmentMinor: drift.Value(currentInvestmentMinor),
        ),
      );
    } else {
      await _db.into(_db.plans).insert(
        PlansCompanion.insert(
          id: const Uuid().v4(),
          profileId: profileId,
          name: drift.Value(name),
          currentAge: drift.Value(currentAge),
          retirementAge: drift.Value(retirementAge),
          monthlyExpenseMinor: drift.Value(monthlyExpenseMinor),
          monthlyInvestmentMinor: drift.Value(monthlyInvestmentMinor),
          annualReturnRate: drift.Value(annualReturnRate),
          inflationRate: drift.Value(inflationRate),
          withdrawalRate: drift.Value(withdrawalRate),
          currentInvestmentMinor: drift.Value(currentInvestmentMinor),
        ),
      );
    }
  }


  Future<Profile> createProfile({
    String? id,
    required String userId,
    required String name,
    String kind = 'personal',
    String baseCurrency = 'INR',
  }) async {
    final profileId = id ?? const Uuid().v4();
    await _db.transaction(() async {
      await _db.into(_db.profiles).insert(
        ProfilesCompanion.insert(
          id: profileId,
          userId: userId,
          name: name,
          kind: kind,
        ),
      );
      await _db.into(_db.preferencesTable).insert(
        PreferencesTableCompanion.insert(
          id: const Uuid().v4(),
          activeProfileId: profileId,
          currency: drift.Value(baseCurrency),
        ),
      );
    });
    return (await (_db.select(_db.profiles)..where((tbl) => tbl.id.equals(profileId))).getSingle());
  }

  void _requirePositiveAmount(int amountMinor) {
    if (amountMinor <= 0) {
      throw ArgumentError('Transaction amount must be greater than zero.');
    }
  }
}

final ledgerServiceProvider = Provider<LedgerService>((ref) {
  final db = ref.watch(databaseProvider);
  return LedgerService(db);
});


final profilesStreamProvider = StreamProvider<List<Profile>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.profiles).watch();
});


final preferencesStreamProvider = StreamProvider<PreferencesTableData?>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  if (profileId == null) return Stream.value(null);
  return (db.select(db.preferencesTable)..where((tbl) => tbl.activeProfileId.equals(profileId)))
      .watchSingleOrNull();
});


final valuationSnapshotsStreamProvider = StreamProvider<List<ValuationSnapshot>>((ref) {
  final db = ref.watch(databaseProvider);
  final profileId = ref.watch(activeProfileIdProvider);
  final query = db.select(db.valuationSnapshots)
    ..orderBy([(tbl) => drift.OrderingTerm.desc(tbl.date)]);
  if (profileId != null) {
    query.where((tbl) => tbl.profileId.equals(profileId));
  }
  return query.watch();
});


final portfolioAssessmentComputationProvider = Provider<AsyncValue<PortfolioAssessment>>((ref) {
  final accountsAsync = ref.watch(accountsStreamProvider);
  final cardsAsync = ref.watch(cardsStreamProvider);
  final transactionsAsync = ref.watch(transactionsStreamProvider);
  final valuationsAsync = ref.watch(valuationSnapshotsStreamProvider);
  final profileId = ref.watch(activeProfileIdProvider) ?? 'default';

  if (accountsAsync.isLoading || cardsAsync.isLoading || transactionsAsync.isLoading) {
    return const AsyncValue.loading();
  }

  final accounts = accountsAsync.value ?? [];
  final cards = cardsAsync.value ?? [];
  final transactions = transactionsAsync.value ?? [];
  final valuations = valuationsAsync.value ?? [];

  final inputAccounts = accounts
      .map(
        (a) => InputAccount(
          id: a.id,
          type: a.type,
          currency: a.currency,
          balanceMinor: a.balanceMinor,
          archived: a.isArchived,
        ),
      )
      .toList();

  final inputCards = cards
      .map(
        (c) => InputCard(
          id: c.id,
          limitMinor: c.limitMinor,
          outstandingMinor: c.outstandingMinor,
          paymentDueAt: c.paymentDueAt,
        ),
      )
      .toList();

  final inputTransactions = transactions
      .map(
        (t) => InputTransaction(
          id: t.id,
          account: t.accountId,
          destinationAccount: t.destinationAccountId,
          type: t.type,
          amountMinor: t.amountMinor,
          category: t.category,
          occurredAt: t.occurredAt,
        ),
      )
      .toList();

  final inputValuations = valuations
      .map(
        (v) => InputValuationHistory(
          date: getCalendarDay(v.date),
          portfolioValueMinor: v.portfolioValueMinor,
          netFlowMinor: v.netFlowMinor,
        ),
      )
      .toList();

  final snapshot = ProfileSnapshot(
    profileId: profileId,
    accounts: inputAccounts,
    cards: inputCards,
    transactions: inputTransactions,
    valuationHistory: inputValuations,
  );

  final assessment = assessPortfolio(snapshot, DateTime.now());
  return AsyncValue.data(assessment);
});

final investmentHoldingsProvider = StreamProvider.autoDispose<List<InvestmentHolding>>((ref) {
  final db = ref.watch(databaseProvider);
  final profile = ref.watch(activeProfileIdProvider);
  if (profile == null) return Stream.value([]);
  return (db.select(
    db.investmentHoldings,
  )..where((h) => h.profileId.equals(profile))).watch();
});

final investmentTransactionsProvider = StreamProvider.autoDispose<List<InvestmentTransaction>>((ref) {
  final db = ref.watch(databaseProvider);
  final profile = ref.watch(activeProfileIdProvider);
  if (profile == null) return Stream.value([]);
  return (db.select(db.investmentTransactions)
        ..where((t) => t.profileId.equals(profile))
        ..orderBy([(t) => drift.OrderingTerm.desc(t.occurredAt)]))
      .watch();
});
