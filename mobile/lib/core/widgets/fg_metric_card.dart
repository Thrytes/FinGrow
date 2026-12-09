import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/typography.dart';

enum MetricCardType { netWorth, invested, spend, dues, document }

class FinGrowMetricCard extends StatelessWidget {
  const FinGrowMetricCard({
    super.key,
    required this.title,
    required this.value,
    this.deltaText,
    this.isPositiveDelta,
    required this.type,
    this.icon,
    this.onTap,
  });

  final String title;
  final String value;
  final String? deltaText;
  final bool? isPositiveDelta;
  final MetricCardType type;
  final IconData? icon;
  final VoidCallback? onTap;

  Color _accentFor(FinGrowPalette fg) {
    return switch (type) {
      MetricCardType.netWorth => fg.primary,
      MetricCardType.invested => fg.accent,
      MetricCardType.spend => fg.warning,
      MetricCardType.dues => fg.danger,
      MetricCardType.document => fg.success,
    };
  }

  Color _washFor(FinGrowPalette fg) {
    return switch (type) {
      MetricCardType.netWorth => fg.primarySoft,
      MetricCardType.invested => fg.pastelPurpleBg,
      MetricCardType.spend => fg.warningLight,
      MetricCardType.dues => fg.dangerLight,
      MetricCardType.document => fg.successLight,
    };
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    const radius = 20.0;
    final accent = _accentFor(fg);
    final wash = _washFor(fg);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fg.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: fg.borderSubtle, width: 1),
            boxShadow: fg.cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: wash,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, size: 16, color: accent),
                      ),
                      const SizedBox(width: 9),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FinGrowTypography.labelMedium.copyWith(
                          color: fg.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: FinGrowTypography.financialMedium.copyWith(
                    color: fg.textPrimary,
                    fontSize: 19,
                    letterSpacing: -0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (deltaText != null) ...[
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      if (isPositiveDelta != null) ...[
                        Icon(
                          isPositiveDelta!
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 12,
                          color: isPositiveDelta! ? fg.success : fg.danger,
                        ),
                        const SizedBox(width: 3),
                      ],
                      Expanded(
                        child: Text(
                          deltaText!,
                          style: FinGrowTypography.labelSmall.copyWith(
                            color: isPositiveDelta == null
                                ? fg.textSecondary
                                : (isPositiveDelta! ? fg.success : fg.danger),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
