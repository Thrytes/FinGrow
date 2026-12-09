import 'package:flutter/material.dart';

import '../theme/palette.dart';

enum FinGrowBackdropStyle {
  overview,
  money,
  cards,
  growth,
  insights,
  documents,
  activity,
  split,
  library,
}


class FinGrowBackdrop extends StatelessWidget {
  const FinGrowBackdrop({
    super.key,
    required this.child,
    required this.style,
    this.accentColor = const Color(0xFFC7D2F5),
  });

  final Widget child;
  final FinGrowBackdropStyle style;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = FinGrowPalette.of(context).isDark;
    return CustomPaint(
      painter: _FinGrowBackdropPainter(style, accentColor, isDark),
      child: child,
    );
  }
}


class FinGrowContourLines extends StatelessWidget {
  const FinGrowContourLines({
    super.key,
    required this.child,
    this.color = Colors.white,
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _FeatureContourPainter(color), child: child);
}

class _FinGrowBackdropPainter extends CustomPainter {
  const _FinGrowBackdropPainter(this.style, this.accentColor, this.dark);

  final FinGrowBackdropStyle style;
  final Color accentColor;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..color = accentColor.withValues(alpha: 0.022)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38);

    final (first, firstRadius, _, _, topY, _) = switch (style) {
      FinGrowBackdropStyle.overview => (
        Offset(size.width * 0.99, size.height * 0.04),
        size.width * 0.24,
        Offset(size.width * 0.01, size.height * 0.82),
        size.width * 0.18,
        38.0,
        115.0,
      ),
      FinGrowBackdropStyle.money => (
        Offset(size.width * 0.02, size.height * 0.11),
        size.width * 0.2,
        Offset(size.width * 0.98, size.height * 0.74),
        size.width * 0.16,
        54.0,
        130.0,
      ),
      FinGrowBackdropStyle.cards => (
        Offset(size.width * 0.98, size.height * 0.12),
        size.width * 0.25,
        Offset(size.width * 0.02, size.height * 0.68),
        size.width * 0.16,
        42.0,
        145.0,
      ),
      FinGrowBackdropStyle.growth => (
        Offset(size.width * 0.03, size.height * 0.08),
        size.width * 0.17,
        Offset(size.width * 0.98, size.height * 0.9),
        size.width * 0.23,
        68.0,
        100.0,
      ),
      FinGrowBackdropStyle.insights => (
        Offset(size.width * 0.96, size.height * 0.08),
        size.width * 0.2,
        Offset(size.width * 0.04, size.height * 0.9),
        size.width * 0.17,
        48.0,
        124.0,
      ),
      FinGrowBackdropStyle.documents => (
        Offset(size.width * 0.96, size.height * 0.03),
        size.width * 0.21,
        Offset(size.width * 0.02, size.height * 0.86),
        size.width * 0.17,
        32.0,
        138.0,
      ),
      FinGrowBackdropStyle.activity => (
        Offset(size.width * 0.04, size.height * 0.04),
        size.width * 0.17,
        Offset(size.width * 0.97, size.height * 0.78),
        size.width * 0.14,
        46.0,
        118.0,
      ),
      FinGrowBackdropStyle.split => (
        Offset(size.width * 0.98, size.height * 0.18),
        size.width * 0.16,
        Offset(size.width * 0.82, size.height * 0.96),
        size.width * 0.24,
        78.0,
        106.0,
      ),
      FinGrowBackdropStyle.library => (
        Offset(size.width * 0.96, size.height * 0.04),
        size.width * 0.18,
        Offset(size.width * 0.04, size.height * 0.92),
        size.width * 0.13,
        36.0,
        144.0,
      ),
    };

    if (!dark) canvas.drawCircle(first, firstRadius, glow);

    final line = Paint()
      ..color = (dark ? Colors.white : const Color(0xFF555F7E)).withValues(
        alpha: dark ? 0.028 : 0.03,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    _drawContourGroup(canvas, size, topY, line, reverse: false);
  }

  void _drawContourGroup(
    Canvas canvas,
    Size size,
    double baseY,
    Paint paint, {
    required bool reverse,
  }) {
    for (var index = 0; index < 3; index++) {
      final offset = index * 19.0;
      final y = baseY + (reverse ? -offset : offset);
      final path = Path()
        ..moveTo(-size.width * 0.12, y)
        ..cubicTo(
          size.width * 0.15,
          y + (reverse ? -35 : 35),
          size.width * 0.42,
          y + (reverse ? 24 : -24),
          size.width * 0.72,
          y + (reverse ? -8 : 8),
        )
        ..cubicTo(
          size.width * 0.91,
          y + (reverse ? -25 : 25),
          size.width * 1.03,
          y + (reverse ? 20 : -20),
          size.width * 1.13,
          y,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FinGrowBackdropPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.dark != dark;
}

class _FeatureContourPainter extends CustomPainter {
  const _FeatureContourPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color.withValues(alpha: 0.075)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var index = 0; index < 3; index++) {
      final y = size.height * (0.84 + index * 0.075);
      final path = Path()
        ..moveTo(size.width * 0.32, y)
        ..cubicTo(
          size.width * 0.5,
          y - 28,
          size.width * 0.68,
          y + 14,
          size.width * 1.06,
          y - 15,
        );
      canvas.drawPath(path, line);
    }
    canvas.drawCircle(
      Offset(size.width * 0.91, size.height * 0.72),
      size.width * 0.17,
      Paint()
        ..color = color.withValues(alpha: 0.055)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _FeatureContourPainter oldDelegate) =>
      oldDelegate.color != color;
}
