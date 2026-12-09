import 'package:flutter/material.dart';

import 'palette.dart';


abstract final class FinGrowColors {

  static Color get primary => FgThemeScope.palette.primary;
  static Color get primaryDark => FgThemeScope.palette.primaryDark;
  static Color get primarySoft => FgThemeScope.palette.primarySoft;
  static Color get accent => FgThemeScope.palette.accent;
  static Color get accentLight => FgThemeScope.palette.accentLight;
  static Color get primaryText => FgThemeScope.palette.primaryText;


  static Color get primaryRoyalBlue => primary;
  static Color get primaryDarkBlue => primaryDark;
  static Color get primaryLightBlue => accentLight;
  static Color get primaryNavy => primaryDark;
  static Color get slate => FgThemeScope.palette.textMuted;


  static Color get background => FgThemeScope.palette.background;
  static Color get surface => FgThemeScope.palette.surface;
  static Color get surfaceSecondary => FgThemeScope.palette.surfaceAlt;
  static Color get surfaceTertiary => FgThemeScope.palette.surfaceTertiary;
  static Color get surfaceMuted => FgThemeScope.palette.surfaceMuted;


  static Color get textPrimary => FgThemeScope.palette.textPrimary;
  static Color get textSecondary => FgThemeScope.palette.textSecondary;
  static Color get textMuted => FgThemeScope.palette.textMuted;
  static Color get textDisabled => FgThemeScope.palette.textDisabled;
  static Color get textOnAccent => FgThemeScope.palette.textOnAccent;


  static Color get border => FgThemeScope.palette.border;
  static Color get borderSubtle => FgThemeScope.palette.borderSubtle;
  static Color get divider => FgThemeScope.palette.divider;


  static Color get success => FgThemeScope.palette.success;
  static Color get successLight => FgThemeScope.palette.successLight;
  static Color get successBorder => FgThemeScope.palette.successBorder;

  static Color get warning => FgThemeScope.palette.warning;
  static Color get warningLight => FgThemeScope.palette.warningLight;
  static Color get warningBorder => FgThemeScope.palette.warningBorder;

  static Color get danger => FgThemeScope.palette.danger;
  static Color get dangerLight => FgThemeScope.palette.dangerLight;
  static Color get dangerBorder => FgThemeScope.palette.dangerBorder;


  static Color get pastelBlueBg => FgThemeScope.palette.pastelBlueBg;
  static Color get pastelBlueBorder => FgThemeScope.palette.pastelBlueBorder;
  static Color get pastelBlueText => FgThemeScope.palette.pastelBlueText;

  static Color get pastelAquaBg => FgThemeScope.palette.pastelAquaBg;
  static Color get pastelAquaBorder => FgThemeScope.palette.pastelAquaBorder;
  static Color get pastelAquaText => FgThemeScope.palette.pastelAquaText;

  static Color get pastelMintBg => FgThemeScope.palette.pastelMintBg;
  static Color get pastelMintBorder => FgThemeScope.palette.pastelMintBorder;
  static Color get pastelMintText => FgThemeScope.palette.pastelMintText;

  static Color get pastelPeachBg => FgThemeScope.palette.pastelPeachBg;
  static Color get pastelPeachBorder => FgThemeScope.palette.pastelPeachBorder;
  static Color get pastelPeachText => FgThemeScope.palette.pastelPeachText;

  static Color get pastelAmberBg => pastelPeachBg;
  static Color get pastelAmberBorder => pastelPeachBorder;
  static Color get pastelAmberText => pastelPeachText;

  static Color get pastelPurpleBg => FgThemeScope.palette.pastelPurpleBg;
  static Color get pastelPurpleBorder => FgThemeScope.palette.pastelPurpleBorder;
  static Color get pastelPurpleText => FgThemeScope.palette.pastelPurpleText;


  static Color get cardNavy => FgThemeScope.palette.cardNavy;
  static Color get cardRoyal => FgThemeScope.palette.cardRoyal;
  static Color get cardSlate => FgThemeScope.palette.cardSlate;
  static Color get cardEmerald => FgThemeScope.palette.cardEmerald;

  static List<BoxShadow> get cardShadow => FgThemeScope.palette.cardShadow;
  static List<BoxShadow> get elevatedShadow => FgThemeScope.palette.elevatedShadow;

  static FinGrowPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark
          ? FinGrowPalette.dark
          : FinGrowPalette.light;
}
