import 'package:flutter/material.dart';

import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/fg_card.dart';


class MetricsRow extends StatelessWidget {
  const MetricsRow({
    super.key,
    required this.incomeMinor,
    required this.spendMinor,
    required this.netMinor,
    required this.hideAmount,
  });

  final int incomeMinor;
  final int spendMinor;
  final int netMinor;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return FinGrowCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MetricColumn(
            label: 'Income',
            minor: incomeMinor,
            color: fg.primary,
            hideAmount: hideAmount,
          ),
          Container(width: 1, height: 30, color: fg.borderSubtle),
          _MetricColumn(
            label: 'Spent',
            minor: spendMinor,
            color: fg.textPrimary,
            hideAmount: hideAmount,
          ),
          Container(width: 1, height: 30, color: fg.borderSubtle),
          _MetricColumn(
            label: 'Net',
            minor: netMinor,
            color: netMinor >= 0 ? fg.success : fg.danger,
            hideAmount: hideAmount,
            includeSign: true,
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.minor,
    required this.color,
    required this.hideAmount,
    this.includeSign = false,
  });

  final String label;
  final int minor;
  final Color color;
  final bool hideAmount;
  final bool includeSign;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: FinGrowTypography.caption),
        const SizedBox(height: 3),
        if (hideAmount)
          Text(
            '••••',
            style: FinGrowTypography.financialSmall.copyWith(
              color: color,
              fontSize: 13,
            ),
          )
        else
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: minor),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                MoneyFormatter.format(
                  Money(value),
                  hideAmount: false,
                  includeSign: includeSign,
                ),
                style: FinGrowTypography.financialSmall.copyWith(
                  color: color,
                  fontSize: 13,
                ),
              );
            },
          ),
      ],
    );
  }
}
