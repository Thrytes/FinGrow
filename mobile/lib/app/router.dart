import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/state/vault_state.dart';
import '../features/accounts/activity_screen.dart';
import '../features/accounts/money_screen.dart';
import '../features/authentication/unlock_screen.dart';
import '../features/authentication/vault_setup_screen.dart';
import '../features/cards/cards_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/documents/documents_screen.dart';
import '../features/grow/grow_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/investments/investments_screen.dart';
import '../features/notifications_capture/capture_inbox_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/receipt_scanner/receipt_scanner_screen.dart';
import '../features/settings/more_screen.dart';
import '../features/settings/permissions_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/split/split_screen.dart';
import 'main_shell.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

final appRouterProvider = Provider<GoRouter>((ref) {
  late final GoRouter router;
  ref.listen(vaultSessionProvider.select((session) => session.isUnlocked), (
    previous,
    next,
  ) {
    if (previous != next) router.refresh();
  });

  router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isUnlocked = ref.read(vaultSessionProvider).isUnlocked;
      final location = state.matchedLocation;
      const publicRoutes = {
        '/splash',
        '/onboarding',
        '/vault-setup',
        '/unlock',
      };

      if (!isUnlocked && !publicRoutes.contains(location)) return '/unlock';
      if (isUnlocked && {'/unlock', '/onboarding'}.contains(location)) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/vault-setup',
        builder: (context, state) => const VaultSetupScreen(),
      ),
      GoRoute(
        path: '/unlock',
        builder: (context, state) => const UnlockScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/money',
                builder: (context, state) => const MoneyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cards',
                builder: (context, state) => const CardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/investments',
                builder: (context, state) => const InvestmentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/activity',
        builder: (context, state) => const ActivityScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/documents',
        builder: (context, state) => DocumentsScreen(reviewId: state.uri.queryParameters['review']),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/insights',
        builder: (context, state) => InsightsScreen(openChat: state.uri.queryParameters['chat'] == '1'),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/grow',
        builder: (context, state) => const GrowScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/split',
        builder: (context, state) => const SplitScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/capture-inbox',
        builder: (context, state) => const CaptureInboxScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/permissions',
        builder: (context, state) => const PermissionsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/receipt-scanner',
        builder: (context, state) => const ReceiptScannerScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
