import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'palette.dart';


abstract final class FinGrowTypography {
  static String get fontFamily => GoogleFonts.plusJakartaSans().fontFamily ?? 'Geist';

  static TextStyle _display({required double fontSize, required double height, required double spacing}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: FgThemeScope.palette.textPrimary,
        letterSpacing: spacing,
        height: height,
      );

  static TextStyle _heading({required double fontSize, required double height, required double spacing}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: FgThemeScope.palette.textPrimary,
        letterSpacing: spacing,
        height: height,
      );

  static TextStyle _body({required double fontSize, required double height, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: weight,
        color: FgThemeScope.palette.textSecondary,
        letterSpacing: -0.1,
        height: height,
      );

  static TextStyle get displayLarge => _display(fontSize: 32, height: 1.12, spacing: -0.8);
  static TextStyle get displayMedium => _display(fontSize: 26, height: 1.18, spacing: -0.6);
  static TextStyle get headingLarge => _heading(fontSize: 23, height: 1.24, spacing: -0.4);
  static TextStyle get headingMedium => _heading(fontSize: 19, height: 1.3, spacing: -0.3);
  static TextStyle get headingSmall => _heading(fontSize: 16, height: 1.4, spacing: -0.2);

  static TextStyle get bodyLarge => _body(fontSize: 15, height: 1.45, weight: FontWeight.w500);
  static TextStyle get bodyMedium => _body(fontSize: 14, height: 1.45);
  static TextStyle get bodySmall => _body(fontSize: 13, height: 1.4);

  static TextStyle get labelLarge => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: FgThemeScope.palette.textPrimary,
    letterSpacing: 0.1,
  );

  static TextStyle get labelMedium => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: FgThemeScope.palette.textSecondary,
    letterSpacing: 0.2,
  );

  static TextStyle get labelSmall => GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: FgThemeScope.palette.textMuted,
    letterSpacing: 0.4,
  );

  static TextStyle get caption => labelSmall;


  static TextStyle get financialLarge => GoogleFonts.plusJakartaSans(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: FgThemeScope.palette.textPrimary,
    letterSpacing: -0.5,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static TextStyle get financialMedium => GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: FgThemeScope.palette.textPrimary,
    letterSpacing: -0.3,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static TextStyle get financialSmall => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: FgThemeScope.palette.textPrimary,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
