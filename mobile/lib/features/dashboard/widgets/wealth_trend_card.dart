import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/state/vault_state.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/fg_card.dart';

enum WealthTrendPeriod {
  oneMonth('1M', Duration(days: 30)),
  threeMonths('3M', Duration(days: 90)),
  sixMonths('6M', Duration(days: 180)),
  oneYear('1Y', Duration(days: 365)),
  all('ALL', null);

  const WealthTrendPeriod(this.label, this.window);

  final String label;
  final Duration? window;
}


class WealthTrendCard extends ConsumerStatefulWidget {
  const WealthTrendCard({super.key});

  @override
  ConsumerState<WealthTrendCard> createState() => _WealthTrendCardState();
}

class _WealthTrendCardState extends ConsumerState<WealthTrendCard> {
  WealthTrendPeriod _period = WealthTrendPeriod.oneYear;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final hideAmount = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final netWorth = ref.watch(netWorthProvider).value ?? Money.zeroINR;
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final snapshots =
        ref.watch(valuationSnapshotsStreamProvider).value ?? const [];

    final investedMinor = accounts
        .where(
          (account) => account.type == 'investment' && account.balanceMinor > 0,
        )
        .fold<int>(0, (sum, account) => sum + account.balanceMinor);

    final cutoff = _period.window == null
        ? null
        : DateTime.now().subtract(_period.window!);
    final windowSnapshots = snapshots
        .where((snapshot) => cutoff == null || !snapshot.date.isBefore(cutoff))
        .toList()
        .reversed
        .toList();

    final series = <int>[
      for (final snapshot in windowSnapshots) snapshot.portfolioValueMinor,
      netWorth.amountMinor,
    ];
    final baseline = windowSnapshots.isEmpty
        ? netWorth.amountMinor
        : windowSnapshots.first.portfolioValueMinor;
    final changeMinor = netWorth.amountMinor - baseline;
    final isPositive = changeMinor >= 0;

    final title = snapshots.isEmpty
        ? 'Your wealth story starts here'
        : isPositive
        ? 'Moving in the right direction'
        : 'A measured pullback';

    String moneyText(int minor) => hideAmount
        ? '••••••'
        : MoneyFormatter.formatReadableCompact(Money(minor));

    String changeText() {
      if (hideAmount) return '••••••';
      final sign = isPositive ? '+' : '-';
      return '$sign${MoneyFormatter.formatReadableCompact(Money(changeMinor.abs()))}';
    }

    return FinGrowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEALTH TREND',
            style: FinGrowTypography.labelSmall.copyWith(
              color: fg.textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(title, style: FinGrowTypography.headingMedium),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final period in WealthTrendPeriod.values) ...[
                  _PeriodPill(
                    label: period.label,
                    selected: period == _period,
                    onTap: () => setState(() => _period = period),
                  ),
                  if (period != WealthTrendPeriod.values.last)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Metric(
                  label: 'Account balance',
                  value: moneyText(netWorth.amountMinor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  label: 'Total invested',
                  value: moneyText(investedMinor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  label: 'Net change',
                  value: changeText(),
                  valueColor: hideAmount
                      ? null
                      : isPositive
                      ? fg.success
                      : fg.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 56,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(
                values: series,
                lineColor: fg.primary,
                fillColor: fg.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? fg.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? fg.primary.withValues(alpha: 0.35)
                : fg.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: FinGrowTypography.labelSmall.copyWith(
            color: selected ? fg.primaryText : fg.textMuted,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FinGrowTypography.caption.copyWith(
            color: fg.textMuted,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: FinGrowTypography.labelMedium.copyWith(
              color: valueColor ?? fg.textPrimary,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.lineColor,
    required this.fillColor,
  });

  final List<int> values;
  final Color lineColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final span = math.max(1, maxValue - minValue);
    final stepX = values.length == 1 ? 0.0 : size.width / (values.length - 1);

    double yFor(int value) {
      final normalized = (value - minValue) / span;
      return size.height - (normalized * (size.height - 6)) - 3;
    }

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(i * stepX, yFor(values[i]));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor.withValues(alpha: 0.22),
            fillColor.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final last = Offset((values.length - 1) * stepX, yFor(values.last));
    canvas.drawCircle(last, 3, Paint()..color = lineColor);
    canvas.drawCircle(
      last,
      5.5,
      Paint()..color = lineColor.withValues(alpha: 0.22),
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.fillColor != fillColor;
}
