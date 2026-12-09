import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/state/vault_state.dart';
import '../core/native/notification_listener_channel.dart';
import '../core/theme/palette.dart';
import '../core/theme/portfolio_visual_theme.dart';
import '../core/theme/theme.dart';
import '../core/theme/theme_mode_provider.dart';
import 'router.dart';

class FinGrowApp extends ConsumerStatefulWidget {
  const FinGrowApp({super.key});

  @override
  ConsumerState<FinGrowApp> createState() => _FinGrowAppState();
}

class _FinGrowAppState extends ConsumerState<FinGrowApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(vaultSessionProvider.notifier).checkAutoLockExpired();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUnlocked = ref.watch(
      vaultSessionProvider.select((session) => session.isUnlocked),
    );
    if (isUnlocked) ref.watch(nativeNotificationServiceProvider);

    final themeMode = ref.watch(themeModePreferenceProvider);
    final isCompact = ref.watch(densityPreferenceProvider) == 'compact';
    final effectiveBrightness = switch (themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.of(context).platformBrightness,
    };
    final isDark = effectiveBrightness == Brightness.dark;

    FgThemeScope.setBrightness(effectiveBrightness);

    return Listener(
      onPointerDown: (_) =>
          ref.read(vaultSessionProvider.notifier).recordActivity(),
      child: MaterialApp.router(
        title: 'FinGrow',
        debugShowCheckedModeBanner: false,
        theme: FinGrowTheme.light(isCompact: isCompact),
        darkTheme: FinGrowTheme.dark(isCompact: isCompact),
        themeMode: themeMode,
        themeAnimationDuration: const Duration(milliseconds: 350),
        themeAnimationCurve: Curves.easeOutCubic,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final scaledText = isCompact
              ? const TextScaler.linear(0.92)
              : mq.textScaler;
          return MediaQuery(
            data: mq.copyWith(textScaler: scaledText),
            child: ScrollConfiguration(
              behavior: const ScrollBehavior().copyWith(
                physics: const ClampingScrollPhysics(),
                overscroll: false,
              ),
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                  statusBarBrightness:
                      isDark ? Brightness.dark : Brightness.light,
                  systemNavigationBarColor: isDark
                      ? FinGrowPalette.dark.surface
                      : FinGrowPalette.light.surface,
                  systemNavigationBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
        routerConfig: ref.watch(appRouterProvider),
      ),
    );
  }
}
