import 'dart:math' as math;

import 'currencies.dart';

enum HealthBand {
  good('good'),
  neutral('neutral'),
  bad('bad'),
  insufficientHistory('insufficient-history');

  const HealthBand(this.value);
  final String value;
}

enum ArtworkState { good, neutral, bad }

class AssessmentComponent<T> {
  const AssessmentComponent({
    required this.earned,
    required this.max,
    required this.available,
    this.details,
  });

  final double earned;
  final double max;
  final bool available;
  final T? details;
}

class OverdueShortfall {
  const OverdueShortfall({
    required this.overdueAmountMinor,
    required this.accessibleCashMinor,
    required this.shortfallMinor,
    required this.reason,
  });

  final int overdueAmountMinor;
  final int accessibleCashMinor;
  final int shortfallMinor;
  final String reason;
}

class PortfolioAssessmentComponents {
  const PortfolioAssessmentComponents({
    required this.cashFlow,
    required this.reserves,
    required this.netWorth,
    required this.creditUtilization,
    required this.paymentCoverage,
    required this.investmentReturn,
    required this.investmentDrawdown,
  });

  final AssessmentComponent<Map<String, dynamic>> cashFlow;
  final AssessmentComponent<Map<String, dynamic>> reserves;
  final AssessmentComponent<Map<String, dynamic>> netWorth;
  final AssessmentComponent<Map<String, dynamic>> creditUtilization;
  final AssessmentComponent<Map<String, dynamic>> paymentCoverage;
  final AssessmentComponent<Map<String, dynamic>> investmentReturn;
  final AssessmentComponent<Map<String, dynamic>> investmentDrawdown;
}

class PortfolioAssessment {
  const PortfolioAssessment({
    required this.band,
    required this.score,
    required this.displayStatus,
    required this.artworkState,
    required this.artworkTitle,
    required this.artworkAlt,
    required this.explanations,
    required this.overdueShortfall,
    required this.cashFlow,
    required this.reserves,
    required this.netWorth,
    required this.creditUtilization,
    required this.paymentCoverage,
    required this.investmentReturn,
    required this.investmentDrawdown,
    required this.eligibleMaximum,
    required this.earnedPoints,
    required this.asOfInstant,
    required this.profileCalendarDay,
    required this.coverageDays,
    required this.baseCurrency,
    required this.timeZone,
    this.investmentEffectiveDate,
    this.fxEffectiveDate,
    this.missingRequirements,
  });

  PortfolioAssessmentComponents get components => PortfolioAssessmentComponents(
    cashFlow: cashFlow,
    reserves: reserves,
    netWorth: netWorth,
    creditUtilization: creditUtilization,
    paymentCoverage: paymentCoverage,
    investmentReturn: investmentReturn,
    investmentDrawdown: investmentDrawdown,
  );

  final HealthBand band;
  final int? score;
  final String displayStatus;
  final ArtworkState artworkState;
  final String artworkTitle;
  final String artworkAlt;
  final List<String> explanations;
  final OverdueShortfall? overdueShortfall;
  final AssessmentComponent<Map<String, dynamic>> cashFlow;
  final AssessmentComponent<Map<String, dynamic>> reserves;
  final AssessmentComponent<Map<String, dynamic>> netWorth;
  final AssessmentComponent<Map<String, dynamic>> creditUtilization;
  final AssessmentComponent<Map<String, dynamic>> paymentCoverage;
  final AssessmentComponent<Map<String, dynamic>> investmentReturn;
  final AssessmentComponent<Map<String, dynamic>> investmentDrawdown;
  final double eligibleMaximum;
  final double earnedPoints;
  final String asOfInstant;
  final String profileCalendarDay;
  final int coverageDays;
  final String baseCurrency;
  final String timeZone;
  final String? investmentEffectiveDate;
  final String? fxEffectiveDate;
  final List<String>? missingRequirements;
}

class InputAccount {
  const InputAccount({
    required this.id,
    required this.type,
    required this.currency,
    required this.balanceMinor,
    this.isAccessible = true,
    this.archived = false,
  });

  final String id;
  final String type;
  final String currency;
  final int balanceMinor;
  final bool isAccessible;
  final bool archived;
}

class InputCard {
  const InputCard({
    required this.id,
    this.limitMinor,
    this.outstandingMinor,
    this.paymentDueAt,
    this.isOverdue = false,
    this.verifiedOverdueMinor,
  });

  final String id;
  final int? limitMinor;
  final int? outstandingMinor;
  final DateTime? paymentDueAt;
  final bool isOverdue;
  final int? verifiedOverdueMinor;
}

class InputTransaction {
  const InputTransaction({
    required this.id,
    required this.account,
    this.destinationAccount,
    required this.type,
    required this.amountMinor,
    this.category,
    required this.occurredAt,
    this.isInvestmentContribution = false,
    this.isInvestmentWithdrawal = false,
  });

  final String id;
  final String account;
  final String? destinationAccount;
  final String type;
  final int amountMinor;
  final String? category;
  final DateTime occurredAt;
  final bool isInvestmentContribution;
  final bool isInvestmentWithdrawal;
}

class InputHolding {
  const InputHolding({
    required this.id,
    required this.account,
    required this.symbol,
    required this.currency,
    required this.quantity,
    this.currentPriceMinor,
    this.costBasisMinor,
    this.valuationEffectiveAt,
  });

  final String id;
  final String account;
  final String symbol;
  final String currency;
  final double quantity;
  final int? currentPriceMinor;
  final int? costBasisMinor;
  final String? valuationEffectiveAt;
}

class InputValuationHistory {
  const InputValuationHistory({
    required this.date,
    required this.portfolioValueMinor,
    this.netFlowMinor = 0,
  });

  final String date;
  final int portfolioValueMinor;
  final int netFlowMinor;
}

class ProfileSnapshot {
  const ProfileSnapshot({
    required this.profileId,
    this.baseCurrency = 'INR',
    this.timeZone = 'Asia/Kolkata',
    required this.accounts,
    this.cards = const [],
    this.transactions = const [],
    this.holdings = const [],
    this.valuationHistory = const [],
    this.knownCoverageDays,
    this.earliestRecordDate,
    this.investmentReturn90Day,
    this.investmentDrawdown90Day,
    this.investmentEffectiveDate,
    this.fxRates = const {},
  });

  final String profileId;
  final String baseCurrency;
  final String timeZone;
  final List<InputAccount> accounts;
  final List<InputCard> cards;
  final List<InputTransaction> transactions;
  final List<InputHolding> holdings;
  final List<InputValuationHistory> valuationHistory;
  final int? knownCoverageDays;
  final String? earliestRecordDate;
  final double? investmentReturn90Day;
  final double? investmentDrawdown90Day;
  final String? investmentEffectiveDate;
  final Map<String, double> fxRates;
}

double _clamp(double x) {
  return math.max(0.0, math.min(1.0, x));
}

String formatCurrencyAmount(int minor, [String currency = 'INR']) {
  final isNegative = minor < 0;
  final absMinor = minor.abs();
  final digits = currencyDecimalDigits(currency);
  final major = absMinor / math.pow(10, digits);

  String formattedNumber;
  if (currency == 'INR') {
    final parts = major.toStringAsFixed(digits).split('.');
    var integerPart = parts[0];
    final decimalPart = parts[1] == '00' ? '' : '.${parts[1]}';

    if (integerPart.length > 3) {
      final lastThree = integerPart.substring(integerPart.length - 3);
      final rest = integerPart.substring(0, integerPart.length - 3);
      final reg = RegExp(r'\B(?=(\d{2})+(?!\d))');
      final restFormatted = rest.replaceAllMapped(reg, (m) => ',');
      integerPart = '$restFormatted,$lastThree';
    }
    formattedNumber = '₹$integerPart$decimalPart';
  } else {
    final symbol = switch (currency) {
      'USD' => r'$',
      'EUR' => '€',
      'GBP' => '£',
      _ => '$currency ',
    };
    final fixed = major.toStringAsFixed(digits);
    final decimalPart = fixed.contains('.')
        ? '.${fixed.split('.').last.replaceAll(RegExp(r'0+$'), '')}'
        : '';
    final intPart = major.truncate().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    formattedNumber = '$symbol$intPart${decimalPart == '.' ? '' : decimalPart}';
  }

  return isNegative ? '-$formattedNumber' : formattedNumber;
}

String getCalendarDay(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

int daysBetween(String dayA, String dayB) {
  final dateA = DateTime.parse('${dayA}T00:00:00Z');
  final dateB = DateTime.parse('${dayB}T00:00:00Z');
  return dateB.difference(dateA).inDays;
}

String subtractDays(String day, int days) {
  final date = DateTime.parse('${day}T00:00:00Z');
  final result = date.subtract(Duration(days: days));
  final y = result.year.toString().padLeft(4, '0');
  final m = result.month.toString().padLeft(2, '0');
  final d = result.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

({
  HealthBand band,
  String displayStatus,
  ArtworkState artworkState,
  String artworkTitle,
  String artworkAlt,
}) mapScoreToHealthBand(int finalScore) {
  if (finalScore >= 70) {
    return (
      band: HealthBand.good,
      displayStatus: 'Strong',
      artworkState: ArtworkState.good,
      artworkTitle: 'Intact',
      artworkAlt: 'Intact emerald ribbon on a green reflective floor',
    );
  } else if (finalScore >= 40) {
    return (
      band: HealthBand.neutral,
      displayStatus: 'Steady',
      artworkState: ArtworkState.neutral,
      artworkTitle: 'Cracked',
      artworkAlt: 'Sapphire ribbon with fractures in the ribbed glass',
    );
  } else {
    return (
      band: HealthBand.bad,
      displayStatus: 'Under pressure',
      artworkState: ArtworkState.bad,
      artworkTitle: 'Shattered',
      artworkAlt: 'Shattered ruby-red glass ribbon on a crimson reflective floor',
    );
  }
}

({double return90Day, double drawdown90Day})? computeFlowAdjustedPerformance(
  List<InputValuationHistory> history,
) {
  if (history.length < 2) return null;

  final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
  double cumulativeMultiplier = 1.0;
  double peakIndex = 1.0;
  double maxDrawdown = 0.0;

  for (var i = 1; i < sorted.length; i++) {
    final prev = sorted[i - 1];
    final curr = sorted[i];
    final netFlow = curr.netFlowMinor;

    final baseVal = prev.portfolioValueMinor;
    if (baseVal <= 0) continue;

    final subReturn = (curr.portfolioValueMinor - netFlow - baseVal) / baseVal;
    cumulativeMultiplier *= (1.0 + subReturn);

    if (cumulativeMultiplier > peakIndex) {
      peakIndex = cumulativeMultiplier;
    } else {
      final currentDrop = (peakIndex - cumulativeMultiplier) / peakIndex;
      if (currentDrop > maxDrawdown) {
        maxDrawdown = currentDrop;
      }
    }
  }

  final return90Day = cumulativeMultiplier - 1.0;
  return (return90Day: return90Day, drawdown90Day: maxDrawdown);
}

PortfolioAssessment assessPortfolio(
  ProfileSnapshot snapshot, [
  DateTime? asOf,
]) {
  final asOfDate = asOf ?? DateTime.now();
  final baseCurrency = snapshot.baseCurrency;
  final timeZone = snapshot.timeZone;
  final profileCalendarDay = getCalendarDay(asOfDate);
  final windowStartDay = subtractDays(profileCalendarDay, 89);

  final accounts = snapshot.accounts.where((a) => !a.archived).toList();
  final cards = snapshot.cards;
  final allTransactions = snapshot.transactions;


  final validTransactions = allTransactions.where((tx) {
    return tx.occurredAt.isBefore(asOfDate) || tx.occurredAt.isAtSameMomentAs(asOfDate);
  }).toList();

  int accessibleCashMinor = 0;
  int investmentBalanceMinor = 0;
  int totalLiabilitiesMinor = 0;

  for (final acc in accounts) {
    final isBankOrCash = acc.type == 'bank' || acc.type == 'cash';
    final isInvestment = acc.type == 'investment';
    final isCredit = acc.type == 'credit' || acc.type == 'credit-card';

    if (acc.currency != baseCurrency) {
      final fx = snapshot.fxRates[acc.currency];
      if (fx != null) {
        final converted = (acc.balanceMinor * fx).round();
        if (isBankOrCash) {
          accessibleCashMinor += converted;
        } else if (isInvestment) {
          investmentBalanceMinor += converted;
        } else if (isCredit) {
          totalLiabilitiesMinor += math.max(0, -converted);
        }
      }
      continue;
    }

    if (isBankOrCash) {
      accessibleCashMinor += acc.balanceMinor;
    } else if (isInvestment) {
      investmentBalanceMinor += math.max(0, acc.balanceMinor);
    } else if (isCredit) {
      totalLiabilitiesMinor += math.max(0, -acc.balanceMinor);
    }
  }

  int totalCardDebtMinor = 0;
  int totalCardLimitMinor = 0;
  bool hasDebtWithUnknownLimit = false;

  for (final card in cards) {
    final outstanding = math.max(0, card.outstandingMinor ?? 0);
    totalCardDebtMinor += outstanding;

    if (card.limitMinor != null && card.limitMinor! > 0) {
      totalCardLimitMinor += card.limitMinor!;
    } else if (outstanding > 0) {
      hasDebtWithUnknownLimit = true;
    }
  }

  int verifiedOverdueMinor = 0;
  int dueNext30DaysMinor = 0;
  final dayPlus30 = subtractDays(profileCalendarDay, -30);

  for (final card in cards) {
    final outstanding = math.max(0, card.outstandingMinor ?? 0);
    if (outstanding <= 0) continue;

    if (card.isOverdue || (card.verifiedOverdueMinor != null && card.verifiedOverdueMinor! > 0)) {
      verifiedOverdueMinor += card.verifiedOverdueMinor ?? outstanding;
    } else if (card.paymentDueAt != null) {
      final dueDay = getCalendarDay(card.paymentDueAt!);
      if (dueDay.compareTo(profileCalendarDay) < 0) {
        verifiedOverdueMinor += outstanding;
      } else if (dueDay.compareTo(dayPlus30) <= 0) {
        dueNext30DaysMinor += outstanding;
      }
    }
  }

  final outstandingDueThrough30Days = verifiedOverdueMinor + dueNext30DaysMinor;

  String? earliestTxDay;
  for (final tx in validTransactions) {
    final txDay = getCalendarDay(tx.occurredAt);
    if (earliestTxDay == null || txDay.compareTo(earliestTxDay) < 0) {
      earliestTxDay = txDay;
    }
  }

  final earliestKnown = snapshot.earliestRecordDate ?? earliestTxDay;
  int coverageDays = 0;
  if (snapshot.knownCoverageDays != null) {
    coverageDays = snapshot.knownCoverageDays!;
  } else if (earliestKnown != null) {
    final effectiveStart = earliestKnown.compareTo(windowStartDay) < 0 ? windowStartDay : earliestKnown;
    coverageDays = math.max(1, daysBetween(effectiveStart, profileCalendarDay) + 1);
  }

  final windowTransactions = validTransactions.where((tx) {
    final txDay = getCalendarDay(tx.occurredAt);
    return txDay.compareTo(windowStartDay) >= 0 && txDay.compareTo(profileCalendarDay) <= 0;
  }).toList();

  int externalIncomeMinor = 0;
  int spendingMinor = 0;

  for (final tx in windowTransactions) {
    if (tx.type == 'income') {
      externalIncomeMinor += tx.amountMinor;
    } else if (tx.type == 'expense') {
      spendingMinor += tx.amountMinor;
    }
  }

  final averageMonthlySpendingMinor = coverageDays > 0 ? ((spendingMinor / coverageDays) * 30).round() : 0;
  final netWorthMinor = accessibleCashMinor + investmentBalanceMinor - (totalLiabilitiesMinor + totalCardDebtMinor);


  final overdueShortfallMinor = verifiedOverdueMinor - math.max(0, accessibleCashMinor).toInt();
  final isOverdueSafeguardTriggered = overdueShortfallMinor > 0;

  OverdueShortfall? overdueShortfall;
  if (isOverdueSafeguardTriggered) {
    final cash = math.max(0, accessibleCashMinor).toInt();
    overdueShortfall = OverdueShortfall(
      overdueAmountMinor: verifiedOverdueMinor,
      accessibleCashMinor: cash,
      shortfallMinor: overdueShortfallMinor,
      reason:
          '${formatCurrencyAmount(verifiedOverdueMinor, baseCurrency)} is overdue and ${formatCurrencyAmount(cash, baseCurrency)} is available, leaving ${formatCurrencyAmount(overdueShortfallMinor, baseCurrency)} uncovered.',
    );
  }


  double cashFlowEarned = 0;
  bool cashFlowAvailable = false;
  double? retainedRate;

  if (externalIncomeMinor > 0) {
    retainedRate = (externalIncomeMinor - spendingMinor) / externalIncomeMinor;
    cashFlowEarned = 30 * _clamp((retainedRate + 0.1) / 0.4);
    cashFlowAvailable = true;
  } else if (spendingMinor > 0) {
    retainedRate = -1.0;
    cashFlowEarned = 0;
    cashFlowAvailable = true;
  } else if (coverageDays >= 30 && accessibleCashMinor > 0) {
    retainedRate = 0.0;
    cashFlowEarned = 30 * _clamp(0.1 / 0.4);
    cashFlowAvailable = true;
  } else {
    cashFlowAvailable = false;
  }


  double reservesEarned = 0;
  bool reservesAvailable = false;
  double? monthsOfReserves;

  if (averageMonthlySpendingMinor > 0) {
    monthsOfReserves = accessibleCashMinor / averageMonthlySpendingMinor;
    reservesEarned = 20 * _clamp(accessibleCashMinor / (3 * averageMonthlySpendingMinor));
    reservesAvailable = true;
  } else if (accessibleCashMinor > 0 && coverageDays >= 30) {
    monthsOfReserves = 10.0;
    reservesEarned = 20;
    reservesAvailable = true;
  } else {
    reservesAvailable = false;
  }


  double netWorthEarned = 0;
  bool netWorthAvailable = false;
  double? netWorthSpendingRatio;

  if (averageMonthlySpendingMinor > 0) {
    netWorthSpendingRatio = netWorthMinor / averageMonthlySpendingMinor;
    netWorthEarned = 5 * _clamp(netWorthMinor / averageMonthlySpendingMinor);
    netWorthAvailable = true;
  } else if (netWorthMinor > 0 && coverageDays >= 30) {
    netWorthSpendingRatio = 10.0;
    netWorthEarned = 5;
    netWorthAvailable = true;
  } else {
    netWorthAvailable = false;
  }


  double creditEarned = 0;
  bool creditAvailable = false;
  double? utilization;

  if (cards.isEmpty && totalLiabilitiesMinor == 0) {
    creditEarned = 15;
    creditAvailable = true;
    utilization = 0.0;
  } else if (hasDebtWithUnknownLimit && totalCardLimitMinor == 0) {
    creditAvailable = false;
  } else if (totalCardLimitMinor > 0) {
    utilization = totalCardDebtMinor / totalCardLimitMinor;
    creditEarned = 15 * _clamp((0.8 - utilization) / 0.6);
    creditAvailable = true;
  } else if (totalCardDebtMinor == 0) {
    utilization = 0.0;
    creditEarned = 15;
    creditAvailable = true;
  } else {
    creditAvailable = false;
  }


  double paymentEarned = 0;
  bool paymentAvailable = false;

  if (outstandingDueThrough30Days == 0) {
    paymentEarned = 10;
    paymentAvailable = true;
  } else if (accessibleCashMinor >= 0) {
    paymentEarned = 10 * _clamp(accessibleCashMinor / outstandingDueThrough30Days);
    paymentAvailable = true;
  } else {
    paymentAvailable = false;
  }


  double returnEarned = 0;
  bool returnAvailable = false;
  double drawdownEarned = 0;
  bool drawdownAvailable = false;

  double? return90Day = snapshot.investmentReturn90Day;
  double? drawdown90Day = snapshot.investmentDrawdown90Day;

  if (return90Day != null) {
    returnEarned = 12 * _clamp((return90Day + 0.1) / 0.15);
    returnAvailable = true;
  }

  if (drawdown90Day != null) {
    drawdownEarned = 8 * _clamp(1 - drawdown90Day / 0.2);
    drawdownAvailable = true;
  }

  if ((!returnAvailable || !drawdownAvailable) && snapshot.valuationHistory.length >= 2) {
    final val = computeFlowAdjustedPerformance(snapshot.valuationHistory);
    if (val != null) {
      if (!returnAvailable) {
        return90Day = val.return90Day;
        returnEarned = 12 * _clamp((return90Day + 0.1) / 0.15);
        returnAvailable = true;
      }
      if (!drawdownAvailable) {
        drawdown90Day = val.drawdown90Day;
        drawdownEarned = 8 * _clamp(1 - drawdown90Day / 0.2);
        drawdownAvailable = true;
      }
    }
  }

  if (!returnAvailable && investmentBalanceMinor == 0 && snapshot.holdings.isEmpty) {
    returnAvailable = false;
    drawdownAvailable = false;
  }

  double eligibleMaximum = 0;
  double earnedPoints = 0;

  if (cashFlowAvailable) {
    eligibleMaximum += 30;
    earnedPoints += cashFlowEarned;
  }
  if (reservesAvailable) {
    eligibleMaximum += 20;
    earnedPoints += reservesEarned;
  }
  if (netWorthAvailable) {
    eligibleMaximum += 5;
    earnedPoints += netWorthEarned;
  }
  if (creditAvailable) {
    eligibleMaximum += 15;
    earnedPoints += creditEarned;
  }
  if (paymentAvailable) {
    eligibleMaximum += 10;
    earnedPoints += paymentEarned;
  }
  if (returnAvailable) {
    eligibleMaximum += 12;
    earnedPoints += returnEarned;
  }
  if (drawdownAvailable) {
    eligibleMaximum += 8;
    earnedPoints += drawdownEarned;
  }

  final rawScore = eligibleMaximum > 0 ? (100 * earnedPoints) / eligibleMaximum : 0.0;
  final finalScore = rawScore.round();

  final missingRequirements = <String>[];
  if (accounts.isEmpty) {
    missingRequirements.add('No financial accounts connected');
  }
  if (coverageDays < 30) {
    missingRequirements.add('${30 - coverageDays} more days of ledger history needed');
  }
  if (eligibleMaximum < 55) {
    missingRequirements.add('At least 55 eligible evaluation points needed (currently ${eligibleMaximum.round()})');
  }

  final hasSufficientHistory = coverageDays >= 30 && eligibleMaximum >= 55 && accounts.isNotEmpty;

  HealthBand band;
  String displayStatus;
  ArtworkState artworkState;
  String artworkTitle;
  String artworkAlt;

  if (isOverdueSafeguardTriggered) {
    band = HealthBand.bad;
    displayStatus = 'Under pressure';
    artworkState = ArtworkState.bad;
    artworkTitle = 'Shattered';
    artworkAlt = 'Shattered ruby-red glass ribbon on a crimson reflective floor';
  } else if (!hasSufficientHistory) {
    band = HealthBand.insufficientHistory;
    displayStatus = 'Building history';
    artworkState = ArtworkState.neutral;
    artworkTitle = 'Building history';
    artworkAlt = 'Sapphire ribbon with fractures in the ribbed glass';
  } else {
    final mapped = mapScoreToHealthBand(finalScore);
    band = mapped.band;
    displayStatus = mapped.displayStatus;
    artworkState = mapped.artworkState;
    artworkTitle = mapped.artworkTitle;
    artworkAlt = mapped.artworkAlt;
  }

  final candidateExplanations = <({String text, double weight})>[];

  if (isOverdueSafeguardTriggered && overdueShortfall != null) {
    candidateExplanations.add((text: overdueShortfall.reason, weight: 1000.0));
  }

  if (monthsOfReserves != null) {
    final monthsText = monthsOfReserves.toStringAsFixed(1);
    candidateExplanations.add((
      text: 'Accessible cash covers $monthsText ${monthsOfReserves == 1 ? 'month' : 'months'} of recorded spending.',
      weight: (monthsOfReserves - 3).abs() * 10.0,
    ));
  }

  if (retainedRate != null) {
    final pct = (retainedRate * 100).round();
    candidateExplanations.add((
      text:
          '${pct >= 0 ? '$pct% retained income surplus' : '${pct.abs()}% operating deficit'} across the 90-day window.',
      weight: (retainedRate - 0.2).abs() * 15.0,
    ));
  }

  if (utilization != null && utilization > 0) {
    final utilPct = (utilization * 100).round();
    candidateExplanations.add((
      text: 'Credit card utilization is at $utilPct% of available limit.',
      weight: utilPct > 50 ? 50.0 : 20.0,
    ));
  }

  if (return90Day != null) {
    final retPct = (return90Day * 100).toStringAsFixed(1);
    candidateExplanations.add((
      text: 'Investment portfolio return is ${return90Day >= 0 ? '+$retPct%' : '$retPct%'} over the last 90 days.',
      weight: return90Day.abs() * 25.0,
    ));
  }

  if (candidateExplanations.isEmpty) {
    if (missingRequirements.isNotEmpty) {
      candidateExplanations.add((text: missingRequirements[0], weight: 100.0));
      if (missingRequirements.length > 1) {
        candidateExplanations.add((text: missingRequirements[1], weight: 90.0));
      }
    } else {
      candidateExplanations.add((text: 'Financial position is balanced across current accounts.', weight: 10.0));
    }
  }

  while (candidateExplanations.length < 2) {
    candidateExplanations.add((text: 'No payment dues or collection shortfalls recorded.', weight: 5.0));
  }

  candidateExplanations.sort((a, b) => b.weight.compareTo(a.weight));
  final explanations = [candidateExplanations[0].text, candidateExplanations[1].text];

  return PortfolioAssessment(
    band: band,
    score: hasSufficientHistory || isOverdueSafeguardTriggered ? finalScore : null,
    displayStatus: displayStatus,
    artworkState: artworkState,
    artworkTitle: artworkTitle,
    artworkAlt: artworkAlt,
    explanations: explanations,
    overdueShortfall: overdueShortfall,
    cashFlow: AssessmentComponent(
      earned: cashFlowEarned,
      max: 30,
      available: cashFlowAvailable,
      details: {
        'retainedRate': retainedRate,
        'incomeMinor': externalIncomeMinor,
        'spendingMinor': spendingMinor,
      },
    ),
    reserves: AssessmentComponent(
      earned: reservesEarned,
      max: 20,
      available: reservesAvailable,
      details: {
        'accessibleCashMinor': accessibleCashMinor,
        'monthsOfSpending': monthsOfReserves,
      },
    ),
    netWorth: AssessmentComponent(
      earned: netWorthEarned,
      max: 5,
      available: netWorthAvailable,
      details: {
        'netWorthMinor': netWorthMinor,
        'monthsOfSpending': netWorthSpendingRatio,
      },
    ),
    creditUtilization: AssessmentComponent(
      earned: creditEarned,
      max: 15,
      available: creditAvailable,
      details: {
        'utilization': utilization,
        'totalDebtMinor': totalCardDebtMinor,
        'totalLimitMinor': totalCardLimitMinor,
      },
    ),
    paymentCoverage: AssessmentComponent(
      earned: paymentEarned,
      max: 10,
      available: paymentAvailable,
      details: {
        'accessibleCashMinor': accessibleCashMinor,
        'outstandingDue30DaysMinor': outstandingDueThrough30Days,
      },
    ),
    investmentReturn: AssessmentComponent(
      earned: returnEarned,
      max: 12,
      available: returnAvailable,
      details: {'return90Day': return90Day},
    ),
    investmentDrawdown: AssessmentComponent(
      earned: drawdownEarned,
      max: 8,
      available: drawdownAvailable,
      details: {'drawdown': drawdown90Day},
    ),
    eligibleMaximum: eligibleMaximum,
    earnedPoints: earnedPoints,
    asOfInstant: asOfDate.toIso8601String(),
    profileCalendarDay: profileCalendarDay,
    coverageDays: coverageDays,
    baseCurrency: baseCurrency,
    timeZone: timeZone,
    investmentEffectiveDate: snapshot.investmentEffectiveDate,
    missingRequirements: missingRequirements.isNotEmpty ? missingRequirements : null,
  );
}
