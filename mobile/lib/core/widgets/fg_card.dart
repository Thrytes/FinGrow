import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/colors.dart';

class FinGrowCard extends StatelessWidget {
  const FinGrowCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 18,
    this.gradient,
    this.elevated = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final Gradient? gradient;
  final bool elevated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final isCompact = Theme.of(context).visualDensity.vertical < 0;
    final effectivePadding = padding ?? EdgeInsets.all(isCompact ? 12 : 18);
    final effectiveRadius =
        isCompact ? (borderRadius - 3).clamp(10, 24).toDouble() : borderRadius;
    final bg = backgroundColor ?? fg.surface;
    final border = borderColor ?? fg.borderSubtle;

    final cardContent = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? bg : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(effectiveRadius),
        border: Border.all(
          color: border == FinGrowColors.border ? fg.borderSubtle : border,
          width: 1,
        ),
        boxShadow: elevated ? fg.elevatedShadow : fg.cardShadow,
      ),
      child: Padding(padding: effectivePadding, child: child),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(effectiveRadius),
          splashColor: fg.primarySoft,
          highlightColor: fg.primarySoft.withValues(alpha: 0.5),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}
