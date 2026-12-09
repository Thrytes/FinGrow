import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/core/money/portfolio_assessment.dart';

void main() {
  group('Portfolio Assessment Engine Tests', () {
    test('Maps scores to health bands correctly', () {
      final strong = mapScoreToHealthBand(85);
      expect(strong.band, HealthBand.good);
      expect(strong.displayStatus, 'Strong');
      expect(strong.artworkState, ArtworkState.good);
      expect(strong.artworkTitle, 'Intact');

      final strongEdge = mapScoreToHealthBand(70);
      expect(strongEdge.band, HealthBand.good);

      final steady = mapScoreToHealthBand(55);
      expect(steady.band, HealthBand.neutral);
      expect(steady.displayStatus, 'Steady');
      expect(steady.artworkState, ArtworkState.neutral);
      expect(steady.artworkTitle, 'Cracked');

      final steadyEdge = mapScoreToHealthBand(40);
      expect(steadyEdge.band, HealthBand.neutral);

      final underPressure = mapScoreToHealthBand(30);
      expect(underPressure.band, HealthBand.bad);
      expect(underPressure.displayStatus, 'Under pressure');
      expect(underPressure.artworkState, ArtworkState.bad);
      expect(underPressure.artworkTitle, 'Shattered');
    });

    test('Reports Building history when history is under 30 days', () {
      final now = DateTime.now();
      final snapshot = ProfileSnapshot(
        profileId: 'p1',
        accounts: [
          const InputAccount(
            id: 'a1',
            type: 'bank',
            currency: 'INR',
            balanceMinor: 5000000,
          ),
        ],
        knownCoverageDays: 15,
        transactions: [
          InputTransaction(
            id: 't1',
            account: 'a1',
            type: 'income',
            amountMinor: 10000000,
            occurredAt: now.subtract(const Duration(days: 5)),
          ),
        ],
      );

      final assessment = assessPortfolio(snapshot, now);
      expect(assessment.band, HealthBand.insufficientHistory);
      expect(assessment.displayStatus, 'Building history');
      expect(assessment.score, isNull);
      expect(assessment.artworkState, ArtworkState.neutral);
      expect(assessment.artworkTitle, 'Building history');
    });

    test('Computes Strong health when metrics are healthy over 30+ days', () {
      final now = DateTime.now();
      final snapshot = ProfileSnapshot(
        profileId: 'p1',
        knownCoverageDays: 90,
        accounts: [
          const InputAccount(
            id: 'a1',
            type: 'bank',
            currency: 'INR',
            balanceMinor: 80000000,
          ),
        ],
        cards: [
          const InputCard(
            id: 'c1',
            limitMinor: 20000000,
            outstandingMinor: 2000000,
          ),
        ],
        transactions: [
          InputTransaction(
            id: 't1',
            account: 'a1',
            type: 'income',
            amountMinor: 30000000,
            occurredAt: now.subtract(const Duration(days: 40)),
          ),
          InputTransaction(
            id: 't2',
            account: 'a1',
            type: 'expense',
            amountMinor: 10000000,
            occurredAt: now.subtract(const Duration(days: 20)),
          ),
        ],
      );

      final assessment = assessPortfolio(snapshot, now);
      expect(assessment.band, HealthBand.good);
      expect(assessment.displayStatus, 'Strong');
      expect(assessment.score, isNotNull);
      expect(assessment.score!, greaterThanOrEqualTo(70));
    });

    test('Overdue safeguard forces Under pressure regardless of other scores', () {
      final now = DateTime.now();
      final snapshot = ProfileSnapshot(
        profileId: 'p1',
        knownCoverageDays: 90,
        accounts: [
          const InputAccount(
            id: 'a1',
            type: 'bank',
            currency: 'INR',
            balanceMinor: 100000,
          ),
        ],
        cards: [
          InputCard(
            id: 'c1',
            limitMinor: 20000000,
            outstandingMinor: 5000000,
            paymentDueAt: now.subtract(const Duration(days: 5)),
          ),
        ],
        transactions: [
          InputTransaction(
            id: 't1',
            account: 'a1',
            type: 'income',
            amountMinor: 30000000,
            occurredAt: now.subtract(const Duration(days: 40)),
          ),
        ],
      );

      final assessment = assessPortfolio(snapshot, now);
      expect(assessment.band, HealthBand.bad);
      expect(assessment.displayStatus, 'Under pressure');
      expect(assessment.artworkState, ArtworkState.bad);
      expect(assessment.artworkTitle, 'Shattered');
      expect(assessment.overdueShortfall, isNotNull);
      expect(assessment.overdueShortfall!.shortfallMinor, greaterThan(0));
      expect(assessment.explanations.first, contains('is overdue'));
    });

    test('Flow-adjusted investment returns compute accurately', () {
      final history = [
        const InputValuationHistory(date: '2026-08-01', portfolioValueMinor: 10000000),
        const InputValuationHistory(date: '2026-09-01', portfolioValueMinor: 11000000, netFlowMinor: 0),
        const InputValuationHistory(date: '2026-10-01', portfolioValueMinor: 10500000, netFlowMinor: 0),
      ];

      final perf = computeFlowAdjustedPerformance(history);
      expect(perf, isNotNull);
      expect(perf!.return90Day, closeTo(0.05, 0.001));
      expect(perf.drawdown90Day, greaterThan(0.0));
    });
  });
}
