import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/palette.dart';
import '../theme/portfolio_visual_theme.dart';

class DesktopAtmosphere extends ConsumerWidget {
  const DesktopAtmosphere({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(portfolioThemeStateProvider);
    final health = themeState.visualTheme;
    final ambientLight = themeState.ambientLight;
    final isDark = FinGrowPalette.of(context).isDark;
    final gradientColors = isDark
        ? null
        : switch (health) {
            PortfolioVisualTheme.good => const [
              Color(0xFFE5F0E7),
              Color(0xFFFFFAFA),
              Color(0xFFD6F5E3),
            ],
            PortfolioVisualTheme.bad => const [
              Color(0xFFF2E5E4),
              Color(0xFFFFFAFA),
              Color(0xFFFFE1D8),
            ],
            PortfolioVisualTheme.neutral => const [
              Color(0xFFE8EFF6),
              Color(0xFFFAF8F8),
              Color(0xFFE8F1F7),
              Color(0xFFD8E9F4),
            ],
          };

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: FinGrowPalette.of(context).background),
        if (ambientLight && gradientColors != null)
          IgnorePointer(
            child: Opacity(
              opacity: 0.06,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradientColors),
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}
