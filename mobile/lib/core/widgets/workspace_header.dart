import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../database/database_providers.dart';
import '../money/money.dart';
import '../money/money_formatter.dart';
import '../state/app_notifications_provider.dart';
import '../state/vault_state.dart';
import '../theme/palette.dart';
import '../theme/portfolio_visual_theme.dart';
import '../theme/typography.dart';
import '../../features/receipt_scanner/receipt_scanner_screen.dart';

class WorkspaceHeader extends ConsumerWidget {
  const WorkspaceHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
    this.actions,
    this.showBackButton,
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;
  final List<Widget>? actions;
  final bool? showBackButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPrivate = ref.watch(
      vaultSessionProvider.select((session) => session.isPrivacyMaskActive),
    );
    final fg = FinGrowPalette.of(context);
    final isCompact = ref.watch(densityPreferenceProvider) == 'compact';

    final remindersAsync = ref.watch(activeRemindersProvider);
    final reminders = remindersAsync.value ?? [];
    final notificationsEnabled = ref.watch(
      notificationsEnabledPreferenceProvider,
    );
    final appNotifs = ref.watch(appNotificationsProvider);
    final totalBadgeCount = reminders.length + appNotifs.unreadCount;

    final headerTitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow.trim().isNotEmpty)
          Text(
            eyebrow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FinGrowTypography.labelSmall.copyWith(
              color: fg.textMuted,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FinGrowTypography.headingSmall.copyWith(color: fg.textPrimary),
        ),
      ],
    );

    final notificationBell = Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: Icon(
            Icons.notifications_none_rounded,
            size: 20,
            color: fg.textSecondary,
          ),
          tooltip: 'Notifications & reviews',
          onPressed: () => _showRemindersDrawer(context, ref, reminders),
        ),
        if (totalBadgeCount > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(3.5),
              decoration: const BoxDecoration(
                color: Color(0xFFDC2626),
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
              child: Text(
                '$totalBadgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );

    final canPop = GoRouter.of(context).canPop();
    final displayBack = showBackButton ?? canPop;

    final utilityActions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: isPrivate
              ? 'Disable privacy masking'
              : 'Enable privacy masking',
          child: IconButton(
            icon: Icon(
              isPrivate
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: isPrivate ? fg.danger : fg.textSecondary,
            ),
            tooltip: isPrivate ? 'Show amounts' : 'Mask amounts',
            onPressed: () {
              final notifier = ref.read(vaultSessionProvider.notifier);
              notifier.togglePrivacyMask();
              final profileId = ref.read(activeProfileIdProvider);
              if (profileId != null) {
                ref
                    .read(vaultPreferencesServiceProvider)
                    .update(
                      profileId: profileId,
                      privacyMode: ref
                          .read(vaultSessionProvider)
                          .isPrivacyMaskActive,
                    )
                    .catchError((_) {});
              }
            },
          ),
        ),
        if (notificationsEnabled && displayBack) notificationBell,
      ],
    );

    final hasActionContent =
        (actions != null && actions!.isNotEmpty) || trailing != null;

    return Padding(
      padding: isCompact
          ? const EdgeInsets.fromLTRB(16, 2, 16, 4)
          : const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (displayBack) ...[
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: fg.textPrimary,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  tooltip: 'Back',
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 6),
              ] else if (notificationsEnabled) ...[
                notificationBell,
                const SizedBox(width: 4),
              ],
              Expanded(child: headerTitle),
              utilityActions,
            ],
          ),
          if (hasActionContent) ...[
            SizedBox(height: isCompact ? 8 : 12),
            Row(
              children: [
                if (actions != null && actions!.isNotEmpty)
                  ...?actions
                else
                  ?trailing,
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showRemindersDrawer(
    BuildContext context,
    WidgetRef ref,
    List<WorkspaceReminderItem> reminders,
  ) {
    final fg = FinGrowPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            decoration: BoxDecoration(
              color: fg.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(top: BorderSide(color: fg.borderSubtle, width: 1)),
              boxShadow: [
                BoxShadow(
                  color: fg.shadowColor.withValues(
                    alpha: fg.isDark ? 0.5 : 0.1,
                  ),
                  blurRadius: 28,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: fg.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Reminders & Commitments',
                          style: FinGrowTypography.headingSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: fg.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: fg.surfaceAlt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${reminders.length} active',
                            style: FinGrowTypography.labelSmall.copyWith(
                              color: fg.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Card balances due (-90d to +30d) & renewals (-90d to +60d)',
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: fg.borderSubtle),
                    const SizedBox(height: 10),
                    Consumer(
                      builder: (drawerContext, drawerRef, _) {
                        final appState = drawerRef.watch(
                          appNotificationsProvider,
                        );
                        final appItems = appState.items;
                        if (appItems.isEmpty && reminders.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36),
                            child: Center(
                              child: Text(
                                'No notifications, AI reviews, or upcoming dues.',
                                style: TextStyle(color: fg.textSecondary),
                              ),
                            ),
                          );
                        }
                        return Flexible(
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              if (appItems.isNotEmpty) ...[
                                Text(
                                  'AI & REVIEW QUEUE',
                                  style: FinGrowTypography.labelSmall.copyWith(
                                    color: fg.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                for (final item in appItems) ...[
                                  _buildAppNotificationTile(
                                    context,
                                    drawerRef,
                                    item,
                                    fg,
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                const SizedBox(height: 8),
                              ],
                              if (reminders.isNotEmpty) ...[
                                Text(
                                  'REMINDERS & DUES',
                                  style: FinGrowTypography.labelSmall.copyWith(
                                    color: fg.textSecondary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                for (final r in reminders) ...[
                                  _buildReminderTile(r),
                                  const SizedBox(height: 8),
                                ],
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppNotificationTile(
    BuildContext context,
    WidgetRef ref,
    AppNotificationItem item,
    FinGrowPalette fg,
  ) {
    final icon = switch (item.kind) {
      AppNotificationKind.receiptReview => Icons.receipt_long_rounded,
      AppNotificationKind.aiInsight => Icons.auto_awesome_rounded,
      AppNotificationKind.money => Icons.account_balance_wallet_outlined,
      AppNotificationKind.document => Icons.description_outlined,
    };
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: item.isProcessing
          ? null
          : () {
              ref.read(appNotificationsProvider.notifier).markRead(item.id);
              Navigator.of(context).pop();
              if (item.kind == AppNotificationKind.receiptReview &&
                  item.receiptPayload != null) {
                showReceiptReviewSheet(
                  context,
                  payload: item.receiptPayload!,
                  notificationId: item.id,
                );
              } else if (item.routeTarget != null) {
                final target = item.routeTarget!;
                const shellTabs = {
                  '/home',
                  '/money',
                  '/cards',
                  '/investments',
                  '/more',
                };
                if (shellTabs.contains(target)) {
                  context.go(target);
                } else {
                  context.push(target);
                }
              }
            },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: item.isRead
              ? fg.surfaceTertiary
              : fg.primarySoft.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.isRead
                ? fg.borderSubtle
                : fg.primary.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: fg.primarySoft,
                borderRadius: BorderRadius.circular(10),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: FinGrowTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: fg.textPrimary,
                    ),
                  ),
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
            if (!item.isProcessing)
              IconButton(
                icon: Icon(Icons.close_rounded, size: 16, color: fg.textMuted),
                onPressed: () => ref
                    .read(appNotificationsProvider.notifier)
                    .dismiss(item.id),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderTile(WorkspaceReminderItem item) {
    final fg = FgThemeScope.palette;
    final isOverdue = item.daysDiff < 0;
    final badgeColor = isOverdue ? fg.danger : fg.warning;
    final badgeBg = isOverdue ? fg.dangerLight : fg.warningLight;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fg.surfaceTertiary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOverdue ? fg.dangerBorder : fg.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 20, color: badgeColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: FinGrowTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: fg.textPrimary,
                  ),
                ),
                Text(
                  item.subtitle,
                  style: FinGrowTypography.caption.copyWith(
                    color: fg.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.amountMinor != null)
                Text(
                  MoneyFormatter.format(Money(item.amountMinor!)),
                  style: FinGrowTypography.financialSmall.copyWith(
                    color: isOverdue ? fg.danger : fg.textPrimary,
                  ),
                ),
              Container(
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isOverdue
                      ? '${item.daysDiff.abs()}d overdue'
                      : 'Due in ${item.daysDiff}d',
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WorkspaceReminderItem {
  const WorkspaceReminderItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.daysDiff,
    required this.icon,
    this.amountMinor,
  });

  final String id;
  final String title;
  final String subtitle;
  final int daysDiff;
  final IconData icon;
  final int? amountMinor;
}


final notificationsEnabledPreferenceProvider = Provider<bool>((ref) {
  final prefs = ref.watch(preferencesStreamProvider).value;
  return prefs?.notificationsEnabled ?? true;
});


final activeRemindersProvider =
    Provider<AsyncValue<List<WorkspaceReminderItem>>>((ref) {
      final cardsAsync = ref.watch(cardsStreamProvider);
      final docsAsync = ref.watch(documentsStreamProvider);

      if (cardsAsync.isLoading || docsAsync.isLoading) {
        return const AsyncValue.loading();
      }

      final cards = cardsAsync.value ?? [];
      final docs = docsAsync.value ?? [];

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final items = <WorkspaceReminderItem>[];


      for (final card in cards) {
        if (card.paymentDueAt == null || card.outstandingMinor <= 0) continue;
        final due = DateTime(
          card.paymentDueAt!.year,
          card.paymentDueAt!.month,
          card.paymentDueAt!.day,
        );
        final diffDays = due.difference(today).inDays;
        if (diffDays >= -90 && diffDays <= 30) {
          items.add(
            WorkspaceReminderItem(
              id: 'card_${card.id}',
              title: '${card.name} payment due',
              subtitle:
                  '${card.cardNetwork} ending in ${card.lastFour ?? "••••"}',
              daysDiff: diffDays,
              icon: Icons.credit_card_rounded,
              amountMinor: card.outstandingMinor,
            ),
          );
        }
      }


      for (final doc in docs) {
        if (doc.renewalAt == null) continue;
        final renewal = DateTime(
          doc.renewalAt!.year,
          doc.renewalAt!.month,
          doc.renewalAt!.day,
        );
        final diffDays = renewal.difference(today).inDays;
        if (diffDays >= -90 && diffDays <= 60) {
          items.add(
            WorkspaceReminderItem(
              id: 'doc_${doc.id}',
              title: '${doc.title} renewal',
              subtitle: '${doc.category.toUpperCase()} policy / contract',
              daysDiff: diffDays,
              icon: Icons.description_outlined,
            ),
          );
        }
      }


      items.sort((a, b) => a.daysDiff.compareTo(b.daysDiff));

      return AsyncValue.data(items);
    });
