import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/encryption/vault_credential_service.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    _continueFromSplash();
  }

  Future<void> _continueFromSplash() async {

    final vaultCheck = VaultCredentialService.hasVault();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final hasVault = await vaultCheck;
    if (!mounted) return;
    context.go(hasVault ? '/unlock' : '/onboarding');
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
      backgroundColor: fg.surface,
      body: Stack(
        alignment: Alignment.center,
        children: [

          CustomPaint(
            size: Size.infinite,
            painter: ConcentricCirclesPainter(fg.accentLight.withValues(alpha: 0.22)),
          ),


          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: fg.primary,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: fg.primary.withValues(
                            alpha: 0.28,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 6,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            width: 6,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            width: 6,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),


                  Text(
                    'FinGrow',
                    style: FinGrowTypography.displayLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(height: 6),


                  Text(
                    'Money, made clear.',
                    style: FinGrowTypography.bodyMedium.copyWith(
                      color: fg.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 32),


                  SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        backgroundColor: fg.borderSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          fg.primary,
                        ),
                        minHeight: 3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ConcentricCirclesPainter extends CustomPainter {
  ConcentricCirclesPainter(this.strokeColor);
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final radii = [130.0, 210.0, 310.0, 430.0];
    for (final r in radii) {
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
