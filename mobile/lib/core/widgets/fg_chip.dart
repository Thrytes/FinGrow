import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/typography.dart';

class FinGrowChip extends StatelessWidget {
  const FinGrowChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.badgeCount,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? fg.primarySoft : fg.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected ? fg.primary.withValues(alpha: 0.35) : fg.borderSubtle,
            width: 1,
          ),
          boxShadow: isSelected ? fg.cardShadow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: isSelected ? fg.primaryText : fg.textSecondary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: FinGrowTypography.labelMedium.copyWith(
                color: fg.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            if (badgeCount != null && badgeCount! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? fg.primary : fg.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: isSelected ? Colors.white : fg.primaryText,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
