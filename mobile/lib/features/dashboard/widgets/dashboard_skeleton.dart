import 'package:flutter/material.dart';

import '../../../core/theme/palette.dart';
import '../../../core/widgets/fg_card.dart';


class DashboardSkeleton extends StatefulWidget {
  const DashboardSkeleton({super.key});

  @override
  State<DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = 0.35 + (_controller.value * 0.3);
              final color = Color.lerp(fg.surfaceAlt, fg.borderSubtle, t)!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(width: 120, height: 12, color: color),
                  const SizedBox(height: 8),
                  _block(width: 180, height: 28, color: color),
                  const SizedBox(height: 20),
                  FinGrowCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _block(width: 90, height: 12, color: color),
                        const SizedBox(height: 10),
                        _block(width: 220, height: 34, color: color),
                        const SizedBox(height: 14),
                        _block(width: 140, height: 16, color: color),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  FinGrowCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 6; i++) ...[
                          _block(width: 14, height: 64, color: color),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        Expanded(
                          child: FinGrowCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _block(width: 60, height: 10, color: color),
                                const SizedBox(height: 10),
                                _block(width: 90, height: 20, color: color),
                              ],
                            ),
                          ),
                        ),
                        if (i < 2) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _block({
    required double width,
    required double height,
    required Color color,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
