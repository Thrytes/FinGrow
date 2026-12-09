import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/database/database_providers.dart';
import '../core/native/local_notifications.dart';
import '../core/state/app_notifications_provider.dart';
import '../core/state/vault_state.dart';
import '../core/sync/vault_sync_service.dart';
import '../core/theme/palette.dart';
import '../core/theme/portfolio_visual_theme.dart';
import '../core/theme/typography.dart';
import '../core/widgets/desktop_atmosphere.dart';
import '../core/widgets/workspace_header.dart';
import '../features/quick_add/quick_add_sheet.dart';
import '../features/receipt_scanner/receipt_scanner_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen>
    with WidgetsBindingObserver {
  Timer? _syncTimer;
  Timer? _debounceTimer;
  Timer? _bannerTimer;
  StreamSubscription<dynamic>? _databaseChanges;
  bool _insightsChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FinGrowLocalNotifications.onSelectRoute = _openRouteFromNotification;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _watchVault();
      _consumePendingNotificationRoute();
      final enabled =
          ref.read(preferencesStreamProvider).value?.notificationsEnabled ??
          true;
      if (enabled) {
        FinGrowLocalNotifications.requestPermission();
      }
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 60), (_) => _sync());
  }

  String? _queuedRoute;

  void _openRouteFromNotification(String route) {
    _queuedRoute = route;
    _consumePendingNotificationRoute();
  }

  Future<void> _consumePendingNotificationRoute() async {
    final route =
        _queuedRoute ?? await FinGrowLocalNotifications.takePendingRoute();
    _queuedRoute = null;
    if (route == null || route.isEmpty || !mounted) return;
    final target = Uri.tryParse(route);
    if (target == null) return;
    final path = target.path;
    const allowedRoutes = {
      '/documents',
      '/insights',
      '/cards',
      '/money',
      '/investments',
      '/grow',
      '/settings',
      '/capture-inbox',
      '/receipt-scanner',
    };
    if (!allowedRoutes.contains(path)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !ref.read(vaultSessionProvider).isUnlocked) return;
      switch (path) {
        case '/money':
          widget.navigationShell.goBranch(1);
        case '/cards':
          widget.navigationShell.goBranch(2);
        case '/investments':
          widget.navigationShell.goBranch(3);
        default:
          context.push(route);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  bool _syncInFlight = false;
  DateTime _lastSyncAt = DateTime.fromMillisecondsSinceEpoch(0);

  void _watchVault() {
    if (!mounted) return;
    try {
      final session = ref.read(vaultSessionProvider);
      if (!session.isUnlocked || session.databaseKey == null) return;
      final database = ref.read(databaseProvider);
      _databaseChanges = database
          .customSelect(
            'SELECT COUNT(*) AS row_count FROM transactions',
            readsFrom: database.allTables.toSet(),
          )
          .watch()
          .listen((_) {
            if (_syncInFlight || VaultSyncService.isRunning) return;
            if (DateTime.now().difference(_lastSyncAt).inSeconds < 10) return;
            _debounceTimer?.cancel();
            _debounceTimer = Timer(const Duration(seconds: 8), _sync);
          });

      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted) _sync();
      });
      _maybeFetchAiInsights();
      _checkRemindersForOs(ref.read(activeRemindersProvider));
    } catch (_) {

    }
  }

  void _checkRemindersForOs(AsyncValue<List<WorkspaceReminderItem>> async) {
    final items = async.value;
    if (items == null || items.isEmpty) return;
    final notifier = ref.read(appNotificationsProvider.notifier);
    for (final item in items) {
      if (item.daysDiff > 7) continue;
      final timing = item.daysDiff < 0
          ? 'Overdue by ${-item.daysDiff}d'
          : item.daysDiff == 0
          ? 'Due today'
          : 'Due in ${item.daysDiff}d';
      final route = item.id.startsWith('card_') ? '/cards' : '/documents';
      notifier.notifyReminderOnce(
        key: 'reminder_${item.id}',
        title: item.title,
        body: '$timing · ${item.subtitle}',
        route: route,
      );
    }
  }

  Future<void> _maybeFetchAiInsights() async {
    if (_insightsChecked || !mounted) return;
    _insightsChecked = true;
    try {
      final accounts = ref.read(accountsStreamProvider).value ?? const [];
      final txs = ref.read(transactionsStreamProvider).value ?? const [];
      if (accounts.isEmpty && txs.isEmpty) return;
      final totalBalance = accounts.fold<int>(0, (s, a) => s + a.balanceMinor);
      await ref
          .read(appNotificationsProvider.notifier)
          .refreshAiInsightsInBackground(
            metrics: {
              'currency': 'INR',
              'totalBalanceMinor': totalBalance,
              'monthlyIncomeMinor': 0,
              'monthlyExpenseMinor': 0,
              'accountCount': accounts.length,
              'cardCount': 0,
            },
          );
    } catch (_) {}
  }

  Future<void> _sync() async {
    if (!mounted || _syncInFlight || VaultSyncService.isRunning) return;
    _syncInFlight = true;
    try {
      final session = ref.read(vaultSessionProvider);
      final databaseKey = session.databaseKey;
      if (!session.isUnlocked || databaseKey == null) return;
      await VaultSyncService.synchronize(
        database: ref.read(databaseProvider),
        databaseKey: databaseKey,
      );
      _lastSyncAt = DateTime.now();
      if (mounted) {
        ref.read(appNotificationsProvider.notifier).clearSyncError();
      }
    } catch (e) {
      if (mounted) {
        ref
            .read(appNotificationsProvider.notifier)
            .reportSyncError(e.toString());
      }
    } finally {
      _syncInFlight = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (ref.read(vaultSessionProvider.notifier).checkAutoLockExpired()) {
        return;
      }
      _sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FinGrowLocalNotifications.onSelectRoute = null;
    _syncTimer?.cancel();
    _debounceTimer?.cancel();
    _bannerTimer?.cancel();
    _databaseChanges?.cancel();
    super.dispose();
  }

  void _onTap(int index) {
    HapticFeedback.selectionClick();
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    final fg = FinGrowPalette.of(context);
    final activeBanner = ref.watch(
      appNotificationsProvider.select((s) => s.activeBanner),
    );
    final isCompact = ref.watch(densityPreferenceProvider) == 'compact';
    ref.listen<AsyncValue<List<WorkspaceReminderItem>>>(
      activeRemindersProvider,
      (_, next) => _checkRemindersForOs(next),
    );
    ref.listen<AppNotificationItem?>(
      appNotificationsProvider.select((s) => s.activeBanner),
      (prev, next) {
        _bannerTimer?.cancel();
        if (next != null && !next.isProcessing) {
          _bannerTimer = Timer(const Duration(seconds: 8), () {
            if (mounted) {
              ref.read(appNotificationsProvider.notifier).clearBanner();
            }
          });
        }
      },
    );

    return Scaffold(
      backgroundColor: fg.background,
      body: DesktopAtmosphere(
        child: Stack(
          children: [
            widget.navigationShell,
            if (activeBanner != null)
                Positioned(
                top: MediaQuery.of(context).padding.top + (isCompact ? 4 : 8),
                left: 16,
                right: 16,
                child: _FloatingNotificationBanner(
                  item: activeBanner,
                  fg: fg,
                  onTap: () {
                    ref
                        .read(appNotificationsProvider.notifier)
                        .markRead(activeBanner.id);
                    ref.read(appNotificationsProvider.notifier).clearBanner();
                    if (activeBanner.kind ==
                            AppNotificationKind.receiptReview &&
                        activeBanner.receiptPayload != null) {
                      showReceiptReviewSheet(
                        context,
                        payload: activeBanner.receiptPayload!,
                        notificationId: activeBanner.id,
                      );
                    } else if (activeBanner.routeTarget != null) {
                      final route = activeBanner.routeTarget!;
                      const shellTabs = {
                        '/home',
                        '/money',
                        '/cards',
                        '/investments',
                        '/more',
                      };
                      if (shellTabs.contains(route)) {
                        context.go(route);
                      } else {
                        context.push(route);
                      }
                    }
                  },
                  onDismiss: () =>
                      ref.read(appNotificationsProvider.notifier).clearBanner(),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showQuickAddSheet(context),
        tooltip: 'Add transaction',
        backgroundColor: fg.primary,
        foregroundColor: fg.textOnAccent,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        child: const Icon(Icons.add_rounded, size: 27),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: fg.surface,
          border: Border(top: BorderSide(color: fg.borderSubtle, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  isSelected: currentIndex == 0,
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.account_balance_wallet_outlined,
                  activeIcon: Icons.account_balance_wallet_rounded,
                  label: 'Money',
                  isSelected: currentIndex == 1,
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.credit_card_outlined,
                  activeIcon: Icons.credit_card_rounded,
                  label: 'Cards',
                  isSelected: currentIndex == 2,
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.trending_up_rounded,
                  activeIcon: Icons.trending_up_rounded,
                  label: 'Investments',
                  isSelected: currentIndex == 3,
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.grid_view_outlined,
                  activeIcon: Icons.grid_view_rounded,
                  label: 'More',
                  isSelected: currentIndex == 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
  }) {
    final fg = FinGrowPalette.of(context);
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          onTap: () => _onTap(index),
          borderRadius: BorderRadius.circular(17),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: isSelected ? fg.primarySoft : Colors.transparent,
              border: isSelected
                  ? Border.all(
                      color: fg.primary.withValues(alpha: 0.3),
                      width: 1,
                    )
                  : null,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    isSelected ? activeIcon : icon,
                    key: ValueKey(isSelected ? activeIcon : icon),
                    size: 19,
                    color: isSelected ? fg.primaryText : fg.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: isSelected ? fg.primaryText : fg.textMuted,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNotificationBanner extends StatelessWidget {
  const _FloatingNotificationBanner({
    required this.item,
    required this.fg,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotificationItem item;
  final FinGrowPalette fg;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final icon = switch (item.kind) {
      AppNotificationKind.receiptReview => Icons.receipt_long_rounded,
      AppNotificationKind.aiInsight => Icons.auto_awesome_rounded,
      AppNotificationKind.money => Icons.account_balance_wallet_outlined,
      AppNotificationKind.document => Icons.description_outlined,
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.isProcessing ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: fg.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: fg.primary.withValues(alpha: 0.4),
              width: 1.2,
            ),
            boxShadow: fg.elevatedShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: fg.primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: item.isProcessing
                    ? Padding(
                        padding: const EdgeInsets.all(9),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg.primary,
                        ),
                      )
                    : Icon(icon, size: 20, color: fg.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FinGrowTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.isProcessing) ...[
                const SizedBox(width: 6),
                TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Review',
                    style: FinGrowTypography.labelSmall.copyWith(
                      color: fg.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              IconButton(
                icon: Icon(Icons.close_rounded, size: 18, color: fg.textMuted),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
