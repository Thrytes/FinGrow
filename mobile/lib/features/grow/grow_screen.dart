import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/portfolio_visual_theme.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';

int? _parseCurrencyMinor(String raw) {
  final value = raw.trim().replaceAll(',', '');
  if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  final major = int.tryParse(parts.first);
  if (major == null) return null;
  final minor = parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0'));
  return major * 100 + minor;
}

class GrowScreen extends ConsumerStatefulWidget {
  const GrowScreen({super.key});

  @override
  ConsumerState<GrowScreen> createState() => _GrowScreenState();
}

class _GrowScreenState extends ConsumerState<GrowScreen> {
  int _activeTabIndex = 0;

  void _showAssumptionsModal(Plan? plan) {
    showFinGrowBottomSheet(
      context: context,
      title: plan == null ? 'Create Freedom Plan' : 'Update Plan Assumptions',
      child: PlanAssumptionsSheet(plan: plan),
    );
  }

  void _showAddGoalModal(BuildContext context) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Add Financial Goal',
      child: const AddGoalSheet(),
    );
  }

  void _showRecordValuationModal(BuildContext context) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Record Portfolio Valuation',
      child: const RecordValuationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hideAmount = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final goals = ref.watch(goalsStreamProvider).value ?? [];
    final plans = ref.watch(plansStreamProvider).value ?? [];
    final plan = plans.isEmpty ? null : plans.first;
    final accounts = ref.watch(accountsStreamProvider).value ?? [];
    final snapshots = ref.watch(valuationSnapshotsStreamProvider).value ?? [];
    final assessmentAsync = ref.watch(portfolioAssessmentProvider);
    final assessment = assessmentAsync.value;
    final themeState = ref.watch(portfolioThemeStateProvider);

    final investmentCorpusMinor = accounts
        .where(
          (account) => account.type == 'investment' && account.balanceMinor > 0,
        )
        .fold<int>(0, (sum, account) => sum + account.balanceMinor);
    final double currentCorpus = investmentCorpusMinor / 100.0;

    final yearsToRetire = plan == null
        ? 0
        : max(1, plan.retirementAge - plan.currentAge);
    final rInflation = (plan?.inflationRate ?? 0) / 100.0;
    final rReturn = (plan?.annualReturnRate ?? 0) / 100.0;
    final rSwr = (plan?.withdrawalRate ?? 0) / 100.0;
    final monthlyExpenses = (plan?.monthlyExpenseMinor ?? 0) / 100.0;
    final monthlyInvestment = (plan?.monthlyInvestmentMinor ?? 0) / 100.0;

    final futureAnnualExpenses =
        monthlyExpenses * 12 * pow(1 + rInflation, yearsToRetire);
    final targetCorpus = plan == null || rSwr <= 0
        ? 0.0
        : futureAnnualExpenses / rSwr;


    final double monthlyRate = rReturn / 12.0;
    final int months = yearsToRetire * 12;
    final double futureLumpSum = currentCorpus * pow(1 + monthlyRate, months);
    final double futureSip = monthlyRate > 0
        ? monthlyInvestment * ((pow(1 + monthlyRate, months) - 1) / monthlyRate)
        : monthlyInvestment * months;
    final double projectedCorpus = futureLumpSum + futureSip;

    final double fundedPct =
        (targetCorpus > 0 ? (projectedCorpus / targetCorpus) * 100.0 : 0.0)
            .clamp(0.0, 100.0)
            .toDouble();
    final double gap = max(0.0, targetCorpus - projectedCorpus);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            WorkspaceHeader(
              eyebrow: 'LONG-TERM PLANNING & VALUATIONS',
              title: 'Freedom plan',
              actions: [
                TextButton.icon(
                  onPressed: () => context.go('/investments'),
                  icon: const Icon(Icons.show_chart_rounded, size: 18),
                  label: const Text('Investments'),
                ),
                const Spacer(),
                FinGrowButton(
                  text: '+ Record Valuation',
                  isCompact: true,
                  onPressed: () => _showRecordValuationModal(context),
                ),
              ],
            ),


            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: FinGrowColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: FinGrowColors.border, width: 1),
                ),
                child: Row(
                  children: [
                    _buildSectionTab('Freedom Plan', 0, themeState),
                    _buildSectionTab('Goals (${goals.length})', 1, themeState),
                    _buildSectionTab(
                      'Valuations (${snapshots.length})',
                      2,
                      themeState,
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_activeTabIndex == 0) ...[
                      _buildFreedomPlanTab(
                        context,
                        plan,
                        assessment,
                        fundedPct,
                        targetCorpus,
                        projectedCorpus,
                        gap,
                        yearsToRetire,
                        investmentCorpusMinor,
                        hideAmount,
                        themeState,
                      ),
                    ] else if (_activeTabIndex == 1) ...[
                      _buildGoalsTab(context, goals, hideAmount, themeState),
                    ] else ...[
                      _buildValuationsTab(
                        context,
                        snapshots,
                        hideAmount,
                        themeState,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTab(
    String title,
    int index,
    PortfolioThemeState themeState,
  ) {
    final isSelected = _activeTabIndex == index;
    final fg = FinGrowPalette.of(context);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _activeTabIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? fg.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FinGrowTypography.labelSmall.copyWith(
              color: isSelected
                  ? themeState.primaryAction
                  : FinGrowColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFreedomPlanTab(
    BuildContext context,
    Plan? plan,
    dynamic assessment,
    double fundedPct,
    double targetCorpus,
    double projectedCorpus,
    double gap,
    int yearsToRetire,
    int investmentCorpusMinor,
    bool hideAmount,
    PortfolioThemeState themeState,
  ) {
    final retComp = assessment?.components.investmentReturn;
    final drawComp = assessment?.components.investmentDrawdown;
    final retVal =
        retComp?.available == true && retComp?.details?.return90Day != null
        ? '${retComp.details.return90Day >= 0 ? '+' : ''}${(retComp.details.return90Day * 100).toStringAsFixed(1)}%'
        : 'No valuation history';
    final drawVal =
        drawComp?.available == true && drawComp?.details?.drawdown != null
        ? '${(drawComp.details.drawdown * 100).toStringAsFixed(1)}%'
        : '0.0%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          children: [
            Expanded(
              child: _buildMetricArticle(
                icon: Icons.trending_up_rounded,
                title: '90D Flow Return',
                value: retVal,
                subtext: 'Source: Saved valuations',
                valueColor: retComp?.available == true
                    ? const Color(0xFF2E6F40)
                    : FinGrowColors.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricArticle(
                icon: Icons.shield_outlined,
                title: '90D Drawdown',
                value: drawVal,
                subtext: '${drawComp?.earned ?? 0} / 8 health pts',
                valueColor: FinGrowColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (plan == null) ...[

          FinGrowCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: themeState.tintWash,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'RETIREMENT & WEALTH COMPOUNDING',
                    style: FinGrowTypography.caption.copyWith(
                      color: themeState.primaryAction,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Design your path to financial freedom.',
                  style: FinGrowTypography.headingMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Calculate your retirement corpus, inflation-adjusted monthly expenses, and milestone trajectory with complete local privacy.',
                  style: FinGrowTypography.bodySmall,
                ),
                const SizedBox(height: 18),
                FinGrowButton(
                  text: '+ Create your freedom plan',
                  onPressed: () => _showAssumptionsModal(null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),


          _buildPillarCard(
            icon: Icons.track_changes_rounded,
            tag: 'Goal-oriented',
            title: 'Target Corpus Projection',
            desc: 'Calculates the future net worth needed to sustain monthly expenses indefinitely without depleting principal.',
          ),
          const SizedBox(height: 10),
          _buildPillarCard(
            icon: Icons.bolt_rounded,
            tag: 'Compound curve',
            title: 'Monthly Trajectory',
            desc: 'Simulates compounding equity contributions across working years with realistic annualized return modeling.',
          ),
          const SizedBox(height: 10),
          _buildPillarCard(
            icon: Icons.shield_outlined,
            tag: 'Inflation-safe',
            title: 'Safe Withdrawal Rate',
            desc: 'Protects against purchasing-power erosion and long-term inflation with conservative distribution benchmarks.',
          ),
        ] else ...[

          FinGrowCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'FINANCIAL FREEDOM PROJECTION',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: themeState.primaryAction,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    InkWell(
                      onTap: () => _showAssumptionsModal(plan),
                      child: Text(
                        'Edit Assumptions',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: themeState.primaryAction,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '$yearsToRetire years to retirement age (${plan.retirementAge})',
                  style: FinGrowTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  MoneyFormatter.format(
                    Money((targetCorpus * 100).round()),
                    hideAmount: hideAmount,
                    compact: true,
                  ),
                  style: FinGrowTypography.financialLarge.copyWith(
                    fontSize: 32,
                    color: FinGrowColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Estimated target using your expenses, ${plan.inflationRate}% inflation, and ${plan.withdrawalRate}% withdrawal rate.',
                  style: FinGrowTypography.bodySmall,
                ),
                const SizedBox(height: 18),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Trajectory Funded: ${fundedPct.toStringAsFixed(0)}%',
                      style: FinGrowTypography.labelMedium.copyWith(
                        color: themeState.primaryAction,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      gap > 0
                          ? '${MoneyFormatter.format(Money((gap * 100).round()), hideAmount: hideAmount, compact: true)} projected gap'
                          : 'Fully Funded! 🎉',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: gap > 0
                            ? const Color(0xFFD97706)
                            : const Color(0xFF2E6F40),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (fundedPct / 100.0).clamp(0.0, 1.0),
                    backgroundColor: FinGrowColors.surfaceSecondary,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      fundedPct >= 70
                          ? const Color(0xFF2E6F40)
                          : fundedPct >= 40
                          ? themeState.primaryAction
                          : const Color(0xFFCD1C18),
                    ),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),


          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.savings_outlined,
                  title: 'Investments',
                  value: MoneyFormatter.format(
                    Money(
                      plan.currentInvestmentMinor > 0
                          ? plan.currentInvestmentMinor
                          : investmentCorpusMinor,
                    ),
                    hideAmount: hideAmount,
                    compact: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.payments_outlined,
                  title: 'Monthly SIP',
                  value: MoneyFormatter.format(
                    Money(plan.monthlyInvestmentMinor),
                    hideAmount: hideAmount,
                    compact: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.show_chart_rounded,
                  title: 'Assumed Return',
                  value: '${plan.annualReturnRate}%',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildGoalsTab(
    BuildContext context,
    List<Goal> goals,
    bool hideAmount,
    PortfolioThemeState themeState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ACTIVE GOALS (${goals.length})',
              style: FinGrowTypography.labelSmall.copyWith(
                color: FinGrowColors.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            InkWell(
              onTap: () => _showAddGoalModal(context),
              child: Text(
                '+ Add Goal',
                style: FinGrowTypography.labelSmall.copyWith(
                  color: themeState.primaryAction,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (goals.isEmpty)
          FinGrowCard(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 36,
                    color: FinGrowColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No financial goals yet',
                    style: FinGrowTypography.headingSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Set milestone targets like Emergency Fund, Home, or Travel.',
                    style: FinGrowTypography.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  FinGrowButton(
                    text: '+ Add Your First Goal',
                    onPressed: () => _showAddGoalModal(context),
                  ),
                ],
              ),
            ),
          )
        else
          for (final goal in goals) ...[
            _buildGoalCard(
              title: goal.title,
              target: Money(goal.targetAmountMinor),
              saved: Money(goal.currentSavedMinor),
              progress: goal.targetAmountMinor > 0
                  ? (goal.currentSavedMinor / goal.targetAmountMinor).clamp(
                      0.0,
                      1.0,
                    )
                  : 0.0,
              targetDate:
                  '${goal.targetDate.day}/${goal.targetDate.month}/${goal.targetDate.year}',
              hideAmount: hideAmount,
              themeState: themeState,
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _buildValuationsTab(
    BuildContext context,
    List<ValuationSnapshot> snapshots,
    bool hideAmount,
    PortfolioThemeState themeState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'SAVED VALUATIONS (${snapshots.length})',
              style: FinGrowTypography.labelSmall.copyWith(
                color: FinGrowColors.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            InkWell(
              onTap: () => _showRecordValuationModal(context),
              child: Text(
                '+ Record Valuation',
                style: FinGrowTypography.labelSmall.copyWith(
                  color: themeState.primaryAction,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (snapshots.isEmpty)
          FinGrowCard(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.history_toggle_off_rounded,
                    size: 36,
                    color: FinGrowColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No valuation history',
                    style: FinGrowTypography.headingSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Record dated portfolio valuations to compute flow-adjusted returns and drawdowns.',
                    style: FinGrowTypography.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FinGrowButton(
                    text: '+ Record First Valuation',
                    onPressed: () => _showRecordValuationModal(context),
                  ),
                ],
              ),
            ),
          )
        else
          for (final snap in snapshots) ...[
            FinGrowCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: themeState.tintWash,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.show_chart_rounded,
                      color: themeState.primaryAction,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          MaterialLocalizations.of(context)
                              .formatMediumDate(snap.date),
                          style: FinGrowTypography.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          snap.netFlowMinor != 0
                              ? 'Net flow: ${MoneyFormatter.format(Money(snap.netFlowMinor), hideAmount: hideAmount, includeSign: true)}'
                              : 'No external flow',
                          style: FinGrowTypography.caption.copyWith(
                            color: FinGrowColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    MoneyFormatter.format(
                      Money(snap.portfolioValueMinor),
                      hideAmount: hideAmount,
                    ),
                    style: FinGrowTypography.financialMedium.copyWith(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  Widget _buildMetricArticle({
    required IconData icon,
    required String title,
    required String value,
    required String subtext,
    required Color valueColor,
  }) {
    final fg = FinGrowPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fg.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.border, width: 1),
        boxShadow: fg.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: fg.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: fg.textSecondary,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: FinGrowTypography.financialMedium.copyWith(
                color: valueColor,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: FinGrowTypography.caption.copyWith(
              color: fg.textSecondary,
              fontSize: 9.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPillarCard({
    required IconData icon,
    required String tag,
    required String title,
    required String desc,
  }) {
    return FinGrowCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FinGrowPalette.of(context).primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: FinGrowPalette.of(context).primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag.toUpperCase(),
                  style: FinGrowTypography.caption.copyWith(
                    color: FinGrowColors.primaryRoyalBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: FinGrowTypography.headingSmall.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: FinGrowTypography.bodySmall.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    final fg = FinGrowPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: fg.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.border, width: 1),
        boxShadow: fg.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: fg.primary),
          const SizedBox(height: 6),
          Text(
            title,
            style: FinGrowTypography.labelSmall.copyWith(
              color: fg.textSecondary,
              fontSize: 9.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: FinGrowTypography.financialSmall.copyWith(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard({
    required String title,
    required Money target,
    required Money saved,
    required double progress,
    required String targetDate,
    required bool hideAmount,
    required PortfolioThemeState themeState,
  }) {
    return FinGrowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: themeState.tintWash,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.flag_rounded,
                  color: themeState.primaryAction,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: FinGrowTypography.headingSmall),
                    Text(
                      'Target: $targetDate',
                      style: FinGrowTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: FinGrowTypography.financialMedium.copyWith(
                  color: progress >= 1.0
                      ? const Color(0xFF2E6F40)
                      : themeState.primaryAction,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: FinGrowColors.surfaceSecondary,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1.0
                    ? const Color(0xFF2E6F40)
                    : themeState.primaryAction,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Saved: ${MoneyFormatter.format(saved, hideAmount: hideAmount)}',
                style: FinGrowTypography.labelSmall.copyWith(
                  color: FinGrowColors.textSecondary,
                ),
              ),
              Text(
                'Target: ${MoneyFormatter.format(target, hideAmount: hideAmount)}',
                style: FinGrowTypography.labelSmall.copyWith(
                  color: FinGrowColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecordValuationSheet extends ConsumerStatefulWidget {
  const RecordValuationSheet({super.key});

  @override
  ConsumerState<RecordValuationSheet> createState() =>
      _RecordValuationSheetState();
}

class _RecordValuationSheetState extends ConsumerState<RecordValuationSheet> {
  final _amountController = TextEditingController();
  final _netFlowController = TextEditingController(text: '0');
  DateTime _effectiveDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _netFlowController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _effectiveDate,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      helpText: 'Select valuation effective date',
    );
    if (picked != null) setState(() => _effectiveDate = picked);
  }

  Future<void> _handleSave() async {
    final valMinor = _parseCurrencyMinor(_amountController.text);
    if (valMinor == null || valMinor < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid portfolio valuation'),
        ),
      );
      return;
    }
    final flowMinor = _parseCurrencyMinor(_netFlowController.text) ?? 0;
    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .recordValuationSnapshot(
            profileId: profileId,
            date: _effectiveDate,
            portfolioValueMinor: valMinor,
            netFlowMinor: flowMinor,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Valuation snapshot recorded successfully.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save valuation: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Record dated portfolio valuations to compute flow-adjusted return and drawdowns accurately.',
            style: FinGrowTypography.bodySmall,
          ),
          const SizedBox(height: 16),
          FinGrowTextField(
            controller: _amountController,
            label: 'CURRENT VALUATION (₹)',
            hintText: 'e.g. 2815420.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _netFlowController,
            label: 'NET FLOW / DEPOSIT SINCE LAST (₹)',
            hintText: '0.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _selectDate,
            icon: const Icon(Icons.event_rounded, size: 18),
            label: Text(
              'Date: ${MaterialLocalizations.of(context).formatMediumDate(_effectiveDate)}',
            ),
          ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: 'Save Valuation',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }
}

class PlanAssumptionsSheet extends ConsumerStatefulWidget {
  const PlanAssumptionsSheet({super.key, required this.plan});
  final Plan? plan;

  @override
  ConsumerState<PlanAssumptionsSheet> createState() =>
      _PlanAssumptionsSheetState();
}

class _PlanAssumptionsSheetState extends ConsumerState<PlanAssumptionsSheet> {
  final _nameController = TextEditingController();
  final _currentAgeController = TextEditingController();
  final _retirementAgeController = TextEditingController();
  final _monthlyExpenseController = TextEditingController();
  final _monthlyInvestmentController = TextEditingController();
  final _returnRateController = TextEditingController();
  final _inflationRateController = TextEditingController();
  final _withdrawalRateController = TextEditingController();
  final _currentInvestmentController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    _nameController.text = p?.name ?? 'My freedom plan';
    _currentAgeController.text = (p?.currentAge ?? 28).toString();
    _retirementAgeController.text = (p?.retirementAge ?? 55).toString();
    _monthlyExpenseController.text = p != null
        ? Money(p.monthlyExpenseMinor).toMajor().toStringAsFixed(0)
        : '50000';
    _monthlyInvestmentController.text = p != null
        ? Money(p.monthlyInvestmentMinor).toMajor().toStringAsFixed(0)
        : '25000';
    _currentInvestmentController.text = p != null
        ? Money(p.currentInvestmentMinor).toMajor().toStringAsFixed(0)
        : '500000';
    _returnRateController.text = (p?.annualReturnRate ?? 12.0).toString();
    _inflationRateController.text = (p?.inflationRate ?? 6.0).toString();
    _withdrawalRateController.text = (p?.withdrawalRate ?? 4.0).toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currentAgeController.dispose();
    _retirementAgeController.dispose();
    _monthlyExpenseController.dispose();
    _monthlyInvestmentController.dispose();
    _currentInvestmentController.dispose();
    _returnRateController.dispose();
    _inflationRateController.dispose();
    _withdrawalRateController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final curAge = int.tryParse(_currentAgeController.text) ?? 28;
    final retAge = int.tryParse(_retirementAgeController.text) ?? 55;
    if (retAge <= curAge) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Retirement age must be greater than current age'),
        ),
      );
      return;
    }

    final expenseMinor =
        _parseCurrencyMinor(_monthlyExpenseController.text) ?? 5000000;
    final investMinor =
        _parseCurrencyMinor(_monthlyInvestmentController.text) ?? 2500000;
    final curInvestMinor =
        _parseCurrencyMinor(_currentInvestmentController.text) ?? 50000000;
    final retRate = double.tryParse(_returnRateController.text) ?? 12.0;
    final infRate = double.tryParse(_inflationRateController.text) ?? 6.0;
    final swrRate = double.tryParse(_withdrawalRateController.text) ?? 4.0;

    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .saveFinancialPlan(
            profileId: profileId,
            name: _nameController.text.trim().isEmpty
                ? 'My freedom plan'
                : _nameController.text.trim(),
            currentAge: curAge,
            retirementAge: retAge,
            monthlyExpenseMinor: expenseMinor,
            monthlyInvestmentMinor: investMinor,
            annualReturnRate: retRate,
            inflationRate: infRate,
            withdrawalRate: swrRate,
            currentInvestmentMinor: curInvestMinor,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Freedom plan updated successfully.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save plan: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FinGrowTextField(
            controller: _nameController,
            label: 'PLAN NAME',
            hintText: 'e.g. My freedom plan',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinGrowTextField(
                  controller: _currentAgeController,
                  label: 'CURRENT AGE',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FinGrowTextField(
                  controller: _retirementAgeController,
                  label: 'RETIREMENT AGE',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _currentInvestmentController,
            label: 'CURRENT INVESTMENTS (₹)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinGrowTextField(
                  controller: _monthlyInvestmentController,
                  label: 'MONTHLY SIP (₹)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FinGrowTextField(
                  controller: _monthlyExpenseController,
                  label: 'MONTHLY EXPENSES (₹)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinGrowTextField(
                  controller: _returnRateController,
                  label: 'RETURN %',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FinGrowTextField(
                  controller: _inflationRateController,
                  label: 'INFLATION %',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FinGrowTextField(
                  controller: _withdrawalRateController,
                  label: 'WITHDRAWAL %',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: widget.plan == null
                ? 'Calculate and Save Plan'
                : 'Update Projection',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }
}

class AddGoalSheet extends ConsumerStatefulWidget {
  const AddGoalSheet({super.key});

  @override
  ConsumerState<AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends ConsumerState<AddGoalSheet> {
  final _titleController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentSavedController = TextEditingController(text: '0');
  DateTime _targetDate = DateTime.now().add(const Duration(days: 365));
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _targetAmountController.dispose();
    _currentSavedController.dispose();
    super.dispose();
  }

  Future<void> _selectTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: now,
      lastDate: DateTime(now.year + 40),
      helpText: 'Select milestone target date',
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a goal title')),
      );
      return;
    }

    final targetMinor = _parseCurrencyMinor(_targetAmountController.text);
    if (targetMinor == null || targetMinor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid target amount')),
      );
      return;
    }

    final savedMinor = _parseCurrencyMinor(_currentSavedController.text) ?? 0;
    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .addGoal(
            profileId: profileId,
            title: title,
            targetAmountMinor: targetMinor,
            currentSavedMinor: savedMinor,
            targetDate: _targetDate,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Goal "$title" created successfully.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save goal: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FinGrowTextField(
            controller: _titleController,
            label: 'GOAL TITLE',
            hintText: 'e.g. Emergency Fund, House Down Payment',
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _targetAmountController,
            label: 'TARGET AMOUNT (₹)',
            hintText: 'e.g. 500000',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _currentSavedController,
            label: 'ALREADY SAVED (₹)',
            hintText: '0.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _selectTargetDate,
            icon: const Icon(Icons.event_available_outlined, size: 18),
            label: Text(
              'Target: ${MaterialLocalizations.of(context).formatMediumDate(_targetDate)}',
            ),
          ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: 'Save Goal',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }
}
