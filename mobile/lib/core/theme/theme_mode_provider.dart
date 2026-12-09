import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


final initialThemeModeProvider = Provider<ThemeMode?>((ref) => null);

class ThemeModePreference extends Notifier<ThemeMode> {
  static const _key = 'fg_theme_mode';

  static Future<ThemeMode> readSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        return ThemeMode.values.firstWhere(
          (mode) => mode.name == raw,
          orElse: () => ThemeMode.system,
        );
      }
    } catch (_) {

    }
    return ThemeMode.system;
  }

  @override
  ThemeMode build() {
    final initial = ref.watch(initialThemeModeProvider);
    if (initial != null) return initial;

    Future.microtask(load);
    return ThemeMode.system;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        state = ThemeMode.values.firstWhere(
          (mode) => mode.name == raw,
          orElse: () => ThemeMode.system,
        );
      }
    } catch (_) {

    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (_) {

    }
  }
}

final themeModePreferenceProvider =
    NotifierProvider<ThemeModePreference, ThemeMode>(ThemeModePreference.new);


Brightness effectiveBrightness(BuildContext context, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => MediaQuery.platformBrightnessOf(context),
  };
}
