import 'dart:math';

class SplitParticipant {
  const SplitParticipant({
    required this.name,
    this.weight = 1.0,
  });

  final String name;
  final double weight;
}

class SplitResult {
  const SplitResult({
    required this.name,
    required this.allocatedMinor,
  });

  final String name;
  final int allocatedMinor;
}

class SettlementTransaction {
  const SettlementTransaction({
    required this.fromName,
    required this.toName,
    required this.amountMinor,
  });

  final String fromName;
  final String toName;
  final int amountMinor;
}

abstract final class SplitCalculator {


  static List<SplitResult> divide({
    required int amountMinor,
    required List<SplitParticipant> participants,
  }) {
    if (participants.isEmpty) return [];
    if (participants.length == 1) {
      return [SplitResult(name: participants.first.name, allocatedMinor: amountMinor)];
    }

    final double totalWeight = participants.fold(0.0, (sum, p) => sum + p.weight);
    if (totalWeight <= 0) {
      throw ArgumentError('Total weight must be positive');
    }

    final List<int> floors = [];
    final List<double> remainders = [];
    int floorSum = 0;

    for (final p in participants) {
      final double exactQuota = amountMinor * (p.weight / totalWeight);
      final int floorVal = exactQuota.floor();
      floors.add(floorVal);
      remainders.add(exactQuota - floorVal);
      floorSum += floorVal;
    }

    int unallocatedPaise = amountMinor - floorSum;


    final List<int> indices = List.generate(participants.length, (i) => i);
    indices.sort((a, b) => remainders[b].compareTo(remainders[a]));

    final List<int> allocated = List.from(floors);
    for (int i = 0; i < unallocatedPaise; i++) {
      final targetIndex = indices[i % participants.length];
      allocated[targetIndex] += 1;
    }

    final List<SplitResult> results = [];
    for (int i = 0; i < participants.length; i++) {
      results.add(SplitResult(
        name: participants[i].name,
        allocatedMinor: allocated[i],
      ));
    }

    return results;
  }


  static List<SettlementTransaction> simplifyDebts(Map<String, int> netBalancesMinor) {
    final List<MapEntry<String, int>> creditors = [];
    final List<MapEntry<String, int>> debtors = [];

    for (final entry in netBalancesMinor.entries) {
      if (entry.value > 0) {
        creditors.add(entry);
      } else if (entry.value < 0) {
        debtors.add(MapEntry(entry.key, entry.value.abs()));
      }
    }

    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    final List<SettlementTransaction> transactions = [];
    int cIdx = 0;
    int dIdx = 0;

    final creditList = creditors.map((e) => MapEntry(e.key, e.value)).toList();
    final debtList = debtors.map((e) => MapEntry(e.key, e.value)).toList();

    while (cIdx < creditList.length && dIdx < debtList.length) {
      final creditor = creditList[cIdx];
      final debtor = debtList[dIdx];

      final int settleAmount = min(creditor.value, debtor.value);
      if (settleAmount > 0) {
        transactions.add(SettlementTransaction(
          fromName: debtor.key,
          toName: creditor.key,
          amountMinor: settleAmount,
        ));
      }

      creditList[cIdx] = MapEntry(creditor.key, creditor.value - settleAmount);
      debtList[dIdx] = MapEntry(debtor.key, debtor.value - settleAmount);

      if (creditList[cIdx].value == 0) cIdx++;
      if (debtList[dIdx].value == 0) dIdx++;
    }

    return transactions;
  }
}
