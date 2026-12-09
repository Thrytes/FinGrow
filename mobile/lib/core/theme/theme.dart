import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'palette.dart';
import 'typography.dart';

abstract final class FinGrowTheme {
  static ThemeData get lightTheme => _build(FinGrowPalette.light);

  static ThemeData get darkTheme => _build(FinGrowPalette.dark);

  static ThemeData light({bool isCompact = false}) =>
      _build(FinGrowPalette.light, isCompact: isCompact);

  static ThemeData dark({bool isCompact = false}) =>
      _build(FinGrowPalette.dark, isCompact: isCompact);

  static ThemeData _build(FinGrowPalette fg, {bool isCompact = false}) {
    final isDark = fg.isDark;
    return ThemeData(
      useMaterial3: true,
      brightness: fg.brightness,
      fontFamily: FinGrowTypography.fontFamily,
      visualDensity: isCompact
          ? const VisualDensity(horizontal: -2, vertical: -2)
          : VisualDensity.standard,
      materialTapTargetSize: isCompact
          ? MaterialTapTargetSize.shrinkWrap
          : MaterialTapTargetSize.padded,
      listTileTheme: ListTileThemeData(
        dense: isCompact,
        minVerticalPadding: isCompact ? 3 : 8,
        horizontalTitleGap: isCompact ? 10 : 14,
      ),
      scaffoldBackgroundColor: fg.background,
      canvasColor: fg.surface,
      colorScheme: ColorScheme(
        brightness: fg.brightness,
        primary: fg.primary,
        onPrimary: fg.textOnAccent,
        primaryContainer: fg.primarySoft,
        onPrimaryContainer: fg.primaryText,
        secondary: fg.accent,
        onSecondary: fg.textOnAccent,
        secondaryContainer: fg.primarySoft,
        onSecondaryContainer: fg.primaryText,
        error: fg.danger,
        onError: fg.textOnAccent,
        surface: fg.surface,
        onSurface: fg.textPrimary,
        surfaceContainerHighest: fg.surfaceAlt,
        onSurfaceVariant: fg.textSecondary,
        outline: fg.border,
        outlineVariant: fg.borderSubtle,
        shadow: fg.shadowColor,
        scrim: const Color(0x66000000),
        inverseSurface: isDark ? fg.background : fg.surfaceAlt,
        onInverseSurface: fg.textPrimary,
        inversePrimary: fg.accent,
        surfaceTint: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: fg.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: isCompact ? 54 : 64,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: fg.surface,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
        iconTheme: IconThemeData(color: fg.textPrimary),
        titleTextStyle: FinGrowTypography.headingLarge,
      ),
      cardTheme: CardThemeData(
        color: fg.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
          side: BorderSide(color: fg.borderSubtle, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: fg.primary,
          foregroundColor: fg.textOnAccent,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: FinGrowTypography.labelLarge.copyWith(color: fg.textOnAccent),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 20,
            vertical: isCompact ? 10 : 14,
          ),
          minimumSize: Size(0, isCompact ? 40 : 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: fg.primary,
          foregroundColor: fg.textOnAccent,
          textStyle: FinGrowTypography.labelLarge.copyWith(color: fg.textOnAccent),
          minimumSize: Size(0, isCompact ? 40 : 48),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 20,
            vertical: isCompact ? 10 : 14,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg.textPrimary,
          side: BorderSide(color: fg.border, width: 1.2),
          textStyle: FinGrowTypography.labelLarge,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 18,
            vertical: isCompact ? 10 : 14,
          ),
          minimumSize: Size(0, isCompact ? 40 : 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: fg.primaryText,
          textStyle: FinGrowTypography.labelLarge.copyWith(color: fg.primaryText),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fg.surface,
        isDense: isCompact,
        contentPadding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 16,
          vertical: isCompact ? 10 : 14,
        ),
        hintStyle: FinGrowTypography.bodyMedium.copyWith(color: fg.textMuted),
        labelStyle: FinGrowTypography.labelMedium.copyWith(color: fg.textSecondary),
        prefixIconColor: fg.textMuted,
        suffixIconColor: fg.textMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: fg.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: fg.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: fg.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: fg.danger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: fg.danger, width: 1.6),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: fg.primary,
        selectionColor: fg.primary.withValues(alpha: 0.25),
        selectionHandleColor: fg.primary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: fg.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: FinGrowTypography.headingMedium,
        contentTextStyle: FinGrowTypography.bodyMedium,
      ),
      dividerTheme: DividerThemeData(
        color: fg.divider,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? fg.surfaceAlt : fg.primaryDark,
        contentTextStyle: FinGrowTypography.bodySmall.copyWith(
          color: fg.textOnAccent,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return fg.textOnAccent;
          }
          return fg.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return fg.primary;
          }
          return fg.border;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return fg.primarySoft;
            return fg.surfaceAlt;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return fg.primaryText;
            return fg.textSecondary;
          }),
          side: WidgetStateProperty.all(BorderSide(color: fg.borderSubtle)),
          textStyle: WidgetStateProperty.all(FinGrowTypography.labelMedium),
          visualDensity: VisualDensity.compact,
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: fg.primary,
        linearTrackColor: fg.surfaceAlt,
        circularTrackColor: fg.surfaceAlt,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const _FadeThroughTransitionsBuilder(),
        },
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? fg.surfaceAlt : fg.primaryDark,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: FinGrowTypography.labelSmall.copyWith(color: fg.textOnAccent),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: fg.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: fg.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: fg.primary,
        headerForegroundColor: fg.textOnAccent,
        todayBorder: BorderSide(color: fg.primary, width: 1.5),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: fg.primary,
        inactiveTrackColor: fg.surfaceAlt,
        thumbColor: fg.primary,
        overlayColor: fg.primary.withValues(alpha: 0.12),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return fg.primary;
          return Colors.transparent;
        }),
        side: BorderSide(color: fg.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return fg.primary;
          return fg.textMuted;
        }),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: FinGrowTypography.bodyMedium,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: fg.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: fg.border),
          ),
        ),
      ),
    );
  }
}


class _FadeThroughTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeThroughTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
