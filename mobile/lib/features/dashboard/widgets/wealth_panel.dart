import 'package:flutter/material.dart';

import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/money/portfolio_assessment.dart';
import '../../../core/theme/portfolio_visual_theme.dart';
import '../../../core/theme/typography.dart';

class WealthPanel extends StatelessWidget {
  const WealthPanel({
    super.key,
    required this.netWorth,
    required this.availableToSpend,
    required this.availablePerDay,
    required this.hideAmount,
    required this.assessment,
    required this.themeState,
  });

  final Money netWorth;
  final Money availableToSpend;
  final Money availablePerDay;
  final bool hideAmount;
  final PortfolioAssessment assessment;
  final PortfolioThemeState themeState;

  @override
  Widget build(BuildContext context) {
    final health = themeState.visualTheme;

    final bgGradient = switch (health) {
      PortfolioVisualTheme.good => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1B4B2A), Color(0xFF2E6F40)],
      ),
      PortfolioVisualTheme.bad => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF660E0C), Color(0xFFCD1C18)],
      ),
      PortfolioVisualTheme.neutral => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF141416), Color(0xFF1B1A17)],
      ),
    };

    final darkShadeColor = switch (health) {
      PortfolioVisualTheme.good => const Color(0xFF1B4B2A),
      PortfolioVisualTheme.bad => const Color(0xFF660E0C),
      PortfolioVisualTheme.neutral => const Color(0xFF141416),
    };

    final artworkPath = hideAmount
        ? PortfolioVisualTheme.neutral.artworkAsset
        : health.artworkAsset;
    final isNeutralArtwork =
        hideAmount || health == PortfolioVisualTheme.neutral;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 236,
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: health == PortfolioVisualTheme.neutral
                ? const Color(0xFF2A2822)
                : health.color.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -10,
              bottom: -10,
              width: 360,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 550),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                child: ShaderMask(
                  key: ValueKey(artworkPath),
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.transparent, Colors.white, Colors.white],
                    stops: [0.0, 0.38, 1.0],
                  ).createShader(bounds),
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.white,
                        Colors.white,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.16, 0.84, 1.0],
                    ).createShader(bounds),
                    child: Image.asset(
                      artworkPath,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      filterQuality: FilterQuality.high,
                      color: isNeutralArtwork ? const Color(0xFFD4AF37) : null,
                      colorBlendMode: isNeutralArtwork ? BlendMode.color : null,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.45, 0.85],
                    colors: [
                      darkShadeColor,
                      darkShadeColor.withValues(alpha: 0.82),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL NET WORTH',
                        style: TextStyle(
                          color: const Color(0xFFE2C058),
                          fontSize: 11.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedMoney(
                        minor: netWorth.amountMinor,
                        hide: hideAmount,
                        compactReadable: true,
                        style: FinGrowTypography.displayLarge.copyWith(
                          color: Colors.white,
                          fontSize: 40,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Available to spend',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 11,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF141416)
                                    .withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Text(
                                hideAmount
                                    ? '••••/day'
                                    : '${MoneyFormatter.formatReadableCompact(availablePerDay)}/day',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: AnimatedMoney(
                              minor: availableToSpend.amountMinor,
                              hide: hideAmount,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedMoney extends StatefulWidget {
  const AnimatedMoney({
    super.key,
    required this.minor,
    required this.hide,
    required this.style,
    this.suffix,
    this.maxLines,
    this.overflow,
    this.compactReadable = false,
  });

  final int minor;
  final bool hide;
  final TextStyle style;
  final String? suffix;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool compactReadable;

  @override
  State<AnimatedMoney> createState() => _AnimatedMoneyState();
}

class _AnimatedMoneyState extends State<AnimatedMoney> {
  late int _beginMinor;

  @override
  void initState() {
    super.initState();
    _beginMinor = widget.minor;
  }

  @override
  void didUpdateWidget(covariant AnimatedMoney oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.minor != widget.minor) {
      _beginMinor = oldWidget.minor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final suffixText = widget.suffix ?? '';
    if (widget.hide) {
      return Text(
        '••••••••$suffixText',
        style: widget.style,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: _beginMinor, end: widget.minor),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final text = widget.compactReadable
            ? MoneyFormatter.formatReadableCompact(Money(value))
            : MoneyFormatter.format(Money(value), hideAmount: false);
        return _RollingMoneyText(
          text: '$text$suffixText',
          style: widget.style,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
        );
      },
    );
  }
}

class _RollingMoneyText extends StatelessWidget {
  const _RollingMoneyText({
    required this.text,
    required this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, -0.35),
          end: Offset.zero,
        ).animate(animation);
        return ClipRect(
          child: SlideTransition(
            position: slide,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );
      },
      child: Text(
        text,
        key: ValueKey<String>(text),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}
