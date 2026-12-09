import 'package:flutter/material.dart';


class FinGrowPalette {
  const FinGrowPalette({
    required this.brightness,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.accent,
    required this.accentLight,
    required this.primaryText,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceTertiary,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.textOnAccent,
    required this.border,
    required this.borderSubtle,
    required this.divider,
    required this.success,
    required this.successLight,
    required this.successBorder,
    required this.warning,
    required this.warningLight,
    required this.warningBorder,
    required this.danger,
    required this.dangerLight,
    required this.dangerBorder,
    required this.pastelBlueBg,
    required this.pastelBlueBorder,
    required this.pastelBlueText,
    required this.pastelAquaBg,
    required this.pastelAquaBorder,
    required this.pastelAquaText,
    required this.pastelMintBg,
    required this.pastelMintBorder,
    required this.pastelMintText,
    required this.pastelPeachBg,
    required this.pastelPeachBorder,
    required this.pastelPeachText,
    required this.pastelPurpleBg,
    required this.pastelPurpleBorder,
    required this.pastelPurpleText,
    required this.cardNavy,
    required this.cardRoyal,
    required this.cardSlate,
    required this.cardEmerald,
    required this.shadowColor,
    required this.shadowSoftColor,
  });

  final Brightness brightness;


  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color accent;
  final Color accentLight;
  final Color primaryText;


  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceTertiary;
  final Color surfaceMuted;


  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textDisabled;
  final Color textOnAccent;


  final Color border;
  final Color borderSubtle;
  final Color divider;


  final Color success;
  final Color successLight;
  final Color successBorder;
  final Color warning;
  final Color warningLight;
  final Color warningBorder;
  final Color danger;
  final Color dangerLight;
  final Color dangerBorder;


  final Color pastelBlueBg;
  final Color pastelBlueBorder;
  final Color pastelBlueText;
  final Color pastelAquaBg;
  final Color pastelAquaBorder;
  final Color pastelAquaText;
  final Color pastelMintBg;
  final Color pastelMintBorder;
  final Color pastelMintText;
  final Color pastelPeachBg;
  final Color pastelPeachBorder;
  final Color pastelPeachText;
  final Color pastelPurpleBg;
  final Color pastelPurpleBorder;
  final Color pastelPurpleText;


  final Color cardNavy;
  final Color cardRoyal;
  final Color cardSlate;
  final Color cardEmerald;


  final Color shadowColor;
  final Color shadowSoftColor;

  bool get isDark => brightness == Brightness.dark;

  List<BoxShadow> get cardShadow => isDark
      ? const []
      : [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: shadowSoftColor.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ];

  List<BoxShadow> get elevatedShadow => isDark
      ? const []
      : [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.13),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: shadowSoftColor.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ];

  static const FinGrowPalette light = FinGrowPalette(
    brightness: Brightness.light,
    primary: Color(0xFF232F78),
    primaryDark: Color(0xFF171E52),
    primarySoft: Color(0xFFE9ECFB),
    accent: Color(0xFF4F71E0),
    accentLight: Color(0xFFC7D2F5),
    primaryText: Color(0xFF232F78),
    background: Color(0xFFF7F8FC),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEEF1FA),
    surfaceTertiary: Color(0xFFF3F5FB),
    surfaceMuted: Color(0xFFF7F8FC),
    textPrimary: Color(0xFF141A33),
    textSecondary: Color(0xFF4A5470),
    textMuted: Color(0xFF7A839E),
    textDisabled: Color(0xFFB7BDCF),
    textOnAccent: Color(0xFFFFFFFF),
    border: Color(0xFFDDE2EE),
    borderSubtle: Color(0xFFE7EAF4),
    divider: Color(0xFFEAEDF5),
    success: Color(0xFF0E9F6E),
    successLight: Color(0xFFE4F7EF),
    successBorder: Color(0xFFBCEBD8),
    warning: Color(0xFFD97706),
    warningLight: Color(0xFFFDF3E3),
    warningBorder: Color(0xFFF6D9AC),
    danger: Color(0xFFDC2626),
    dangerLight: Color(0xFFFCEBEB),
    dangerBorder: Color(0xFFF5C6C6),
    pastelBlueBg: Color(0xFFE9ECFB),
    pastelBlueBorder: Color(0xFFC7D2F5),
    pastelBlueText: Color(0xFF232F78),
    pastelAquaBg: Color(0xFFE2F6ED),
    pastelAquaBorder: Color(0xFFB2E6CF),
    pastelAquaText: Color(0xFF0E7A52),
    pastelMintBg: Color(0xFFEAF9EF),
    pastelMintBorder: Color(0xFFBCE8CF),
    pastelMintText: Color(0xFF12693F),
    pastelPeachBg: Color(0xFFFDF3E3),
    pastelPeachBorder: Color(0xFFF6D9AC),
    pastelPeachText: Color(0xFF9A5B06),
    pastelPurpleBg: Color(0xFFF0ECFD),
    pastelPurpleBorder: Color(0xFFD7CBF6),
    pastelPurpleText: Color(0xFF5B3FA8),
    cardNavy: Color(0xFF171E52),
    cardRoyal: Color(0xFF24307A),
    cardSlate: Color(0xFF3C4766),
    cardEmerald: Color(0xFF2E6B57),
    shadowColor: Color(0xFF232F78),
    shadowSoftColor: Color(0xFF232F78),
  );

  static const FinGrowPalette dark = FinGrowPalette(
    brightness: Brightness.dark,
    primary: Color(0xFFD4AF37),
    primaryDark: Color(0xFF9E7F26),
    primarySoft: Color(0xFF262114),
    accent: Color(0xFFE5C76B),
    accentLight: Color(0xFF362E18),
    primaryText: Color(0xFFE2C058),
    background: Color(0xFF0A0A0B),
    surface: Color(0xFF141416),
    surfaceAlt: Color(0xFF1C1C1F),
    surfaceTertiary: Color(0xFF18181B),
    surfaceMuted: Color(0xFF0A0A0B),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF71717A),
    textDisabled: Color(0xFF3F3F46),
    textOnAccent: Color(0xFF0A0A0B),
    border: Color(0xFF27272A),
    borderSubtle: Color(0xFF1F1F23),
    divider: Color(0xFF1F1F23),
    success: Color(0xFF34D399),
    successLight: Color(0xFF0F2A20),
    successBorder: Color(0xFF1D4C3A),
    warning: Color(0xFFFBBF24),
    warningLight: Color(0xFF2B2113),
    warningBorder: Color(0xFF4A3A1C),
    danger: Color(0xFFF87171),
    dangerLight: Color(0xFF33181B),
    dangerBorder: Color(0xFF572329),
    pastelBlueBg: Color(0xFF18203F),
    pastelBlueBorder: Color(0xFF2A3A6E),
    pastelBlueText: Color(0xFFA9BCFF),
    pastelAquaBg: Color(0xFF0F2A20),
    pastelAquaBorder: Color(0xFF1D4C3A),
    pastelAquaText: Color(0xFF6EE7B7),
    pastelMintBg: Color(0xFF102A1F),
    pastelMintBorder: Color(0xFF1D4C3A),
    pastelMintText: Color(0xFF6EE7B7),
    pastelPeachBg: Color(0xFF2B2113),
    pastelPeachBorder: Color(0xFF4A3A1C),
    pastelPeachText: Color(0xFFFCD34D),
    pastelPurpleBg: Color(0xFF241C45),
    pastelPurpleBorder: Color(0xFF3E2E6E),
    pastelPurpleText: Color(0xFFC4B5FD),
    cardNavy: Color(0xFF10163D),
    cardRoyal: Color(0xFF1D2866),
    cardSlate: Color(0xFF333E5C),
    cardEmerald: Color(0xFF204A3D),
    shadowColor: Color(0xFF000000),
    shadowSoftColor: Color(0xFF000000),
  );

  static FinGrowPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}


extension FinGrowPaletteContextX on BuildContext {
  FinGrowPalette get fg => FinGrowPalette.of(this);
}


abstract final class FgThemeScope {
  static Brightness _brightness = Brightness.light;

  static Brightness get brightness => _brightness;
  static bool get isDark => _brightness == Brightness.dark;

  static void setBrightness(Brightness value) => _brightness = value;

  static FinGrowPalette get palette => _brightness == Brightness.dark
      ? FinGrowPalette.dark
      : FinGrowPalette.light;
}
