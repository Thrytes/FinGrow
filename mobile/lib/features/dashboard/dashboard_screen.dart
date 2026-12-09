import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/money/portfolio_assessment.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/portfolio_visual_theme.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/workspace_header.dart';
import '../quick_add/quick_add_sheet.dart';
import '../search/inline_search_field.dart';
import 'widgets/cash_flow_card.dart';
import 'widgets/dashboard_skeleton.dart';
import 'widgets/metrics_row.dart';
import 'widgets/wealth_panel.dart';
import 'widgets/wealth_trend_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final hideAmount = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final userName = ref.watch(
      vaultSessionProvider.select((s) => s.activeUserName),
    );
    final activeProfileId = ref.watch(activeProfileIdProvider);
    final trimmedName = userName.trim();
    final firstName = trimmedName.isEmpty
        ? ''
        : trimmedName.split(RegExp(r'\s+')).first;

    final themeState = ref.watch(portfolioThemeStateProvider);
    final fg = FinGrowPalette.of(context);
    final assessmentAsync = ref.watch(portfolioAssessmentProvider);
    final assessment =
        assessmentAsync.value ??
        assessPortfolio(
          ProfileSnapshot(
            profileId: activeProfileId ?? 'default',
            accounts: const [],
          ),
        );

    final netWorthAsync = ref.watch(netWorthProvider);
    final safeToSpendAsync = ref.watch(safeToSpendProvider);
    final accountsAsync = ref.watch(accountsStreamProvider);
    final cardsAsync = ref.watch(cardsStreamProvider);
    final allTxAsync = ref.watch(transactionsStreamProvider);
    final subscriptionsAsync = ref.watch(subscriptionsStreamProvider);
    final emisAsync = ref.watch(emisStreamProvider);

    if (netWorthAsync.hasError ||
        safeToSpendAsync.hasError ||
        accountsAsync.hasError) {
      return Scaffold(
        backgroundColor: FinGrowPalette.of(context).background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 48,
                    color: FinGrowPalette.of(context).danger,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Data Unavailable',
                    style: FinGrowTypography.headingMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unable to retrieve financial metrics. Please retry.',
                    style: FinGrowTypography.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FinGrowButton(
                    text: 'Retry',
                    onPressed: () {
                      ref.invalidate(accountsStreamProvider);
                      ref.invalidate(netWorthProvider);
                      ref.invalidate(safeToSpendProvider);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (netWorthAsync.isLoading ||
        safeToSpendAsync.isLoading ||
        accountsAsync.isLoading) {
      return const DashboardSkeleton();
    }

    final netWorth = netWorthAsync.value ?? Money.zeroINR;
    final safeToSpendMonthly = safeToSpendAsync.value ?? Money.zeroINR;
    final safeToSpendDaily = Money(safeToSpendMonthly.amountMinor ~/ 30);
    final accounts = accountsAsync.value ?? [];
    final cards = cardsAsync.value ?? [];
    final allTx = allTxAsync.value ?? [];
    final subscriptions = subscriptionsAsync.value ?? [];
    final emis = emisAsync.value ?? [];

    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    int currentMonthSpendMinor = 0;
    int currentMonthIncomeMinor = 0;
    for (final tx in allTx) {
      final txMonth = DateTime(tx.occurredAt.year, tx.occurredAt.month);
      if (txMonth == currentMonth) {
        if (tx.type == 'expense') currentMonthSpendMinor += tx.amountMinor;
        if (tx.type == 'income') currentMonthIncomeMinor += tx.amountMinor;
      }
    }
    final monthlyNetMinor = currentMonthIncomeMinor - currentMonthSpendMinor;

    final flowMonths = <DateTime>[];
    final monthInflows = <DateTime, int>{};
    final monthOutflows = <DateTime, int>{};

    for (var i = 5; i >= 0; i--) {
      var year = now.year;
      var month = now.month - i;
      while (month <= 0) {
        month += 12;
        year -= 1;
      }
      final date = DateTime(year, month);
      flowMonths.add(date);
      monthInflows[date] = 0;
      monthOutflows[date] = 0;
    }

    for (final tx in allTx) {
      final txMonth = DateTime(tx.occurredAt.year, tx.occurredAt.month);
      if (monthInflows.containsKey(txMonth)) {
        if (tx.type == 'income') {
          monthInflows[txMonth] = (monthInflows[txMonth] ?? 0) + tx.amountMinor;
        } else if (tx.type == 'expense') {
          monthOutflows[txMonth] =
              (monthOutflows[txMonth] ?? 0) + tx.amountMinor;
        }
      }
    }

    final today = DateTime(now.year, now.month, now.day);
    final dueCutoff = today.add(const Duration(days: 30));
    int outlookCommitmentsMinor = 0;
    for (final sub in subscriptions) {
      if (sub.nextRenewalAt != null &&
          !sub.nextRenewalAt!.isBefore(today) &&
          !sub.nextRenewalAt!.isAfter(dueCutoff)) {
        outlookCommitmentsMinor += sub.amountMinor;
      }
    }
    for (final emi in emis) {
      if (!emi.nextDueAt.isBefore(today) && !emi.nextDueAt.isAfter(dueCutoff)) {
        outlookCommitmentsMinor += emi.monthlyEmiMinor;
      }
    }
    for (final card in cards) {
      if (card.paymentDueAt != null &&
          !card.paymentDueAt!.isBefore(today) &&
          !card.paymentDueAt!.isAfter(dueCutoff)) {
        outlookCommitmentsMinor += card.outstandingMinor;
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(accountsStreamProvider);
            ref.invalidate(cardsStreamProvider);
            ref.invalidate(transactionsStreamProvider);
            ref.invalidate(valuationSnapshotsStreamProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              0,
              0,
              0,
              themeState.pagePadding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WorkspaceHeader(
                  eyebrow:
                      '${_getTimeGreeting()}${firstName.isEmpty ? "" : ", $firstName"}',
                  title: 'Portfolio overview',
                  actions: [
                    const Expanded(
                      child: InlineSearchField(
                        hintText: 'Search accounts, cards, activity',
                      ),
                    ),
                    const SizedBox(width: 10),
                    FinGrowButton(
                      text: 'Add transaction',
                      variant: FinGrowButtonVariant.soft,
                      icon: Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: fg.primaryText,
                      ),
                      isFullWidth: false,
                      height: 36,
                      onPressed: () => showQuickAddSheet(context),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: themeState.pagePadding.left,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      WealthPanel(
                        netWorth: netWorth,
                        availableToSpend: safeToSpendMonthly,
                        availablePerDay: safeToSpendDaily,
                        hideAmount: hideAmount,
                        assessment: assessment,
                        themeState: themeState,
                      ),
                      const SizedBox(height: 18),
                      const WealthTrendCard(),
                      const SizedBox(height: 18),
                      CashFlowCard(
                        flowMonths: flowMonths,
                        inflows: monthInflows,
                        outflows: monthOutflows,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Your accounts',
                            style: FinGrowTypography.headingMedium,
                          ),
                          InkWell(
                            onTap: () => context.go('/money'),
                            child: Text(
                              'View all',
                              style: FinGrowTypography.labelMedium.copyWith(
                                color: fg.primaryText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 102,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final acc in accounts) ...[
                              _buildAccountTile(
                                name: acc.name,
                                institution: acc.institution,
                                amount: Money(acc.balanceMinor),
                                icon: acc.type == 'cash'
                                    ? Icons.wallet_rounded
                                    : (acc.type == 'investment'
                                          ? Icons.show_chart_rounded
                                          : Icons.account_balance_rounded),
                                hideAmount: hideAmount,
                                isLiability: acc.balanceMinor < 0,
                              ),
                              const SizedBox(width: 12),
                            ],
                            for (final card in cards) ...[
                              _buildAccountTile(
                                name: 'Card •• ${card.lastFour ?? ""}',
                                institution: card.name,
                                amount: Money(-card.outstandingMinor),
                                icon: Icons.credit_card_rounded,
                                hideAmount: hideAmount,
                                isLiability: true,
                              ),
                              const SizedBox(width: 12),
                            ],
                            _buildAddAccountButton(
                              onTap: () => context.go('/money'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      MetricsRow(
                        incomeMinor: currentMonthIncomeMinor,
                        spendMinor: currentMonthSpendMinor,
                        netMinor: monthlyNetMinor,
                        hideAmount: hideAmount,
                      ),
                      const SizedBox(height: 18),
                      _buildOutlookCard(outlookCommitmentsMinor, hideAmount),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutlookCard(int commitmentsMinor, bool hideAmount) {
    final fg = FinGrowPalette.of(context);
    return FinGrowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('30-day outlook', style: FinGrowTypography.headingSmall),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: fg.surfaceAlt,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Scheduled',
                  style: FinGrowTypography.caption.copyWith(
                    color: fg.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Upcoming committed dues and scheduled bills across cards, EMIs, and subscriptions.',
            style: FinGrowTypography.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                hideAmount
                    ? '••••••••'
                    : MoneyFormatter.format(Money(commitmentsMinor)),
                style: FinGrowTypography.financialMedium.copyWith(
                  color: commitmentsMinor > 0 ? fg.warning : fg.success,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'due in next 30 days',
                style: FinGrowTypography.caption.copyWith(color: fg.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAccountTile({
    required String name,
    required String institution,
    required Money amount,
    required IconData icon,
    required bool hideAmount,
    required bool isLiability,
  }) {
    final fg = FinGrowPalette.of(context);
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fg.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.borderSubtle),
        boxShadow: fg.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [fg.primarySoft, fg.accentLight],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: fg.primaryText),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  institution,
                  style: FinGrowTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: FinGrowTypography.caption.copyWith(
                  color: fg.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                MoneyFormatter.format(amount, hideAmount: hideAmount),
                style: FinGrowTypography.financialSmall.copyWith(
                  color: isLiability ? fg.danger : fg.textPrimary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddAccountButton({required VoidCallback onTap}) {
    final fg = FinGrowPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fg.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fg.accentLight),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: fg.primary, size: 24),
            const SizedBox(height: 4),
            Text(
              '+ Add account',
              style: TextStyle(
                color: fg.primary,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
