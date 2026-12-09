import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/core/money/split_calculator.dart';

void main() {
  group('SplitCalculator Largest-Remainder Tests', () {
    test('Splits odd amount evenly across 3 people with exact paise sum', () {

      final participants = [
        const SplitParticipant(name: 'Alice'),
        const SplitParticipant(name: 'Bob'),
        const SplitParticipant(name: 'Charlie'),
      ];

      final results = SplitCalculator.divide(
        amountMinor: 10000,
        participants: participants,
      );

      expect(results.length, 3);
      final totalAllocated = results.fold(0, (sum, r) => sum + r.allocatedMinor);
      expect(totalAllocated, 10000);
      expect(results[0].allocatedMinor, 3334);
      expect(results[1].allocatedMinor, 3333);
      expect(results[2].allocatedMinor, 3333);
    });

    test('Splits ₹1.00 (100 paise) across 6 people with zero lost paise', () {
      final participants = List.generate(6, (i) => SplitParticipant(name: 'User $i'));
      final results = SplitCalculator.divide(
        amountMinor: 100,
        participants: participants,
      );

      final totalAllocated = results.fold(0, (sum, r) => sum + r.allocatedMinor);
      expect(totalAllocated, 100);

      expect(results.where((r) => r.allocatedMinor == 17).length, 4);
      expect(results.where((r) => r.allocatedMinor == 16).length, 2);
    });

    test('Simplifies 3-party debt settlement to minimum number of transfers', () {


      final netBalances = {
        'Alice': 200000,
        'Bob': -100000,
        'Charlie': -100000,
      };

      final settlements = SplitCalculator.simplifyDebts(netBalances);
      expect(settlements.length, 2);
      expect(settlements.any((s) => s.fromName == 'Bob' && s.toName == 'Alice' && s.amountMinor == 100000), isTrue);
      expect(settlements.any((s) => s.fromName == 'Charlie' && s.toName == 'Alice' && s.amountMinor == 100000), isTrue);
    });
  });
}
