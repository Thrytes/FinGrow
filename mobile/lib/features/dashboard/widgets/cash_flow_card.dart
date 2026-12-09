import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/palette.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/fg_card.dart';

class CashFlowCard extends StatelessWidget {
  const CashFlowCard({
    super.key,
    required this.flowMonths,
    required this.inflows,
    required this.outflows,
  });

  final List<DateTime> flowMonths;
  final Map<DateTime, int> inflows;
  final Map<DateTime, int> outflows;

  String _monthLabel(DateTime month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);

    int maxFlowMinor = 0;
    for (final month in flowMonths) {
      final inVal = inflows[month] ?? 0;
      final outVal = outflows[month] ?? 0;
      if (inVal > maxFlowMinor) maxFlowMinor = inVal;
      if (outVal > maxFlowMinor) maxFlowMinor = outVal;
    }
    final scaleMax = math.max(1, maxFlowMinor);

    return FinGrowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cash flow', style: FinGrowTypography.headingSmall),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: fg.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text('In', style: FinGrowTypography.caption),
                  const SizedBox(width: 10),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: fg.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text('Out', style: FinGrowTypography.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 110,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final month in flowMonths) ...[
                  _FlowBar(
                    label: _monthLabel(month),
                    inflowMinor: inflows[month] ?? 0,
                    outflowMinor: outflows[month] ?? 0,
                    scaleMax: scaleMax,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowBar extends StatelessWidget {
  const _FlowBar({
    required this.label,
    required this.inflowMinor,
    required this.outflowMinor,
    required this.scaleMax,
  });

  final String label;
  final int inflowMinor;
  final int outflowMinor;
  final int scaleMax;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final targetIn = inflowMinor <= 0
        ? 0.0
        : math.max(3.0, (inflowMinor / scaleMax) * 65.0);
    final targetOut = outflowMinor <= 0
        ? 0.0
        : math.max(3.0, (outflowMinor / scaleMax) * 65.0);

    Widget bar(double height, Color color) {
      return Container(
        width: 8,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: targetIn),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, height, _) =>
                  bar(height, height > 0 ? fg.primary : Colors.transparent),
            ),
            const SizedBox(width: 3),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: targetOut),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, height, _) => bar(
                height,
                height > 0 ? fg.textSecondary : Colors.transparent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(label, style: FinGrowTypography.caption.copyWith(fontSize: 10)),
      ],
    );
  }
}
