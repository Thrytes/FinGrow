import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_providers.dart';
import '../money/portfolio_assessment.dart';
import '../state/vault_state.dart';

enum PortfolioVisualTheme {
  good(
    name: 'good',
    color: Color(0xFF2E6F40),
    washColor: Color(0x142E6F40),
    borderColor: Color(0x332E6F40),
    artworkAsset: 'assets/images/portfolio-art-strong.webp',
  ),
  neutral(
    name: 'neutral',
    color: Color(0xFFD4AF37),
    washColor: Color(0x1AD4AF37),
    borderColor: Color(0x40D4AF37),
    artworkAsset: 'assets/images/portfolio-art-steady.webp',
  ),
  bad(
    name: 'bad',
    color: Color(0xFFCD1C18),
    washColor: Color(0x14CD1C18),
    borderColor: Color(0x33CD1C18),
    artworkAsset: 'assets/images/portfolio-art-under-pressure.webp',
  );

  const PortfolioVisualTheme({
    required this.name,
    required this.color,
    required this.washColor,
    required this.borderColor,
    required this.artworkAsset,
  });

  final String name;
  final Color color;
  final Color washColor;
  final Color borderColor;
  final String artworkAsset;

  Color get primaryAction => color;
  Color get tintWash => washColor;
}

class PortfolioThemeState {
  const PortfolioThemeState({
    required this.assessment,
    required this.visualTheme,
    required this.activeHealth,
    required this.isPrivate,
    required this.ambientLight,
    required this.density,
  });

  final PortfolioAssessment? assessment;
  final PortfolioVisualTheme visualTheme;
  final PortfolioVisualTheme activeHealth;
  final bool isPrivate;
  final bool ambientLight;
  final String density;

  Color get primaryAction => visualTheme.color;
  Color get tintWash => visualTheme.washColor;
  Color get borderColor => visualTheme.borderColor;
  Color get color => visualTheme.color;
  Color get washColor => visualTheme.washColor;
  String get artworkAsset => visualTheme.artworkAsset;

  EdgeInsets get pagePadding => density == 'compact'
      ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
      : const EdgeInsets.symmetric(horizontal: 20, vertical: 16);

  EdgeInsets get cardPadding => density == 'compact'
      ? const EdgeInsets.all(12)
      : const EdgeInsets.all(18);

  double get cardSpacing => density == 'compact' ? 10.0 : 16.0;
}


final portfolioThemeStateProvider = Provider<PortfolioThemeState>((ref) {
  final isPrivate = ref.watch(
    vaultSessionProvider.select((session) => session.isPrivacyMaskActive),
  );

  PortfolioVisualTheme activeHealth = PortfolioVisualTheme.neutral;

  final assessmentAsync = ref.watch(portfolioAssessmentProvider);
  final assessment = assessmentAsync.value;
  if (assessment != null) {
    if (assessment.artworkState == ArtworkState.good) {
      activeHealth = PortfolioVisualTheme.good;
    } else if (assessment.artworkState == ArtworkState.bad) {
      activeHealth = PortfolioVisualTheme.bad;
    } else {
      activeHealth = PortfolioVisualTheme.neutral;
    }
  }

  final visualTheme = isPrivate ? PortfolioVisualTheme.neutral : activeHealth;

  final ambientLight = ref.watch(ambientLightPreferenceProvider);
  final density = ref.watch(densityPreferenceProvider);

  return PortfolioThemeState(
    assessment: assessment,
    visualTheme: visualTheme,
    activeHealth: activeHealth,
    isPrivate: isPrivate,
    ambientLight: ambientLight,
    density: density,
  );
});


final ambientLightPreferenceProvider = Provider<bool>((ref) {
  final prefs = ref.watch(preferencesStreamProvider).value;
  return prefs?.ambientLight ?? true;
});


final densityPreferenceProvider = Provider<String>((ref) {
  final prefs = ref.watch(preferencesStreamProvider).value;
  return prefs?.density ?? 'comfortable';
});


final localInsightsPreferenceProvider = Provider<bool>((ref) {
  final prefs = ref.watch(preferencesStreamProvider).value;
  return prefs?.localInsights ?? false;
});


final portfolioAssessmentProvider = Provider<AsyncValue<PortfolioAssessment>>((
  ref,
) {
  final isReady = ref.watch(
    vaultSessionProvider.select(
      (session) => session.isUnlocked && session.databaseKey != null,
    ),
  );
  if (!isReady) {
    return const AsyncValue.loading();
  }
  return ref.watch(portfolioAssessmentComputationProvider);
});
