import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  final List<Map<String, String>> _pages = [
    {
      'title': 'Take control of your money',
      'subtitle': 'Track, plan and grow your wealth — all in one private workspace.',
    },
    {
      'title': 'Capture effortlessly',
      'subtitle': 'Record everyday cash expenses in seconds. Scan receipts and import notifications securely.',
    },
    {
      'title': 'Private by design',
      'subtitle': 'Your financial data is encrypted locally before touching your disk. No tracking, zero telemetry.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return Scaffold(
      backgroundColor: fg.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 32),


              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: fg.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(width: 3, height: 10, color: Colors.white),
                          const SizedBox(width: 2),
                          Container(width: 3, height: 18, color: Colors.white),
                          const SizedBox(width: 2),
                          Container(width: 3, height: 14, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'FinGrow',
                    style: FinGrowTypography.headingLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
              const Spacer(),


              SizedBox(
                height: 220,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          page['title']!,
                          textAlign: TextAlign.center,
                          style: FinGrowTypography.displayLarge.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            page['subtitle']!,
                            textAlign: TextAlign.center,
                            style: FinGrowTypography.bodyLarge.copyWith(
                              color: fg.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),


              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final isActive = _currentPage == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isActive ? fg.primary : fg.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
              const Spacer(),


              FinGrowButton(
                text: 'Create Workspace →',
                onPressed: () => context.go('/vault-setup'),
              ),
              const SizedBox(height: 12),
              FinGrowButton(
                text: 'I already have a vault',
                variant: FinGrowButtonVariant.outlined,
                onPressed: () => context.go('/unlock'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
