import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/native/notification_listener_channel.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_card.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen>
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
      ref.invalidate(notificationAccessStatusProvider);
    }
  }

  Future<void> _openNotificationSettings() async {
    await ref
        .read(nativeNotificationServiceProvider)
        .openNotificationAccessSettings();
  }

  @override
  Widget build(BuildContext context) {
    final notificationAccess = ref.watch(notificationAccessStatusProvider);
    final granted = notificationAccess.value ?? false;
    final accessLabel = notificationAccess.isLoading
        ? 'Checking…'
        : notificationAccess.hasError
        ? 'Unavailable'
        : granted
        ? 'Enabled'
        : 'Off';
    final accessColor = granted ? FinGrowColors.success : FinGrowColors.warning;

    return Scaffold(
      backgroundColor: FinGrowPalette.of(context).background,
      appBar: AppBar(title: const Text('Privacy & permissions')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            FinGrowCard(
              backgroundColor: FinGrowColors.surfaceSecondary,
              borderColor: FinGrowColors.pastelBlueBorder,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR CONTROLS',
                    style: FinGrowTypography.labelSmall.copyWith(
                      color: FinGrowColors.primaryRoyalBlue,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'FinGrow keeps your finance data on this device. Optional capture stays off until you enable it in Android settings.',
                    style: FinGrowTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'SYSTEM CAPABILITIES',
              style: FinGrowTypography.labelSmall.copyWith(
                color: FinGrowColors.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            _PermissionTile(
              title: 'Payment notification access',
              description: 'Reads alerts from a fixed list of supported banking and payment apps. FinGrow only parses a local draft for your review.',
              status: accessLabel,
              color: accessColor,
              icon: Icons.notifications_active_outlined,
              actionLabel: granted
                  ? 'Manage Android access'
                  : 'Open Android settings',
              onAction: _openNotificationSettings,
            ),
            _PermissionTile(
              title: 'Text message import',
              description: 'Share a single transaction message into FinGrow to create a review draft. FinGrow does not read your SMS inbox.',
              status: 'Manual only',
              color: FinGrowColors.primaryRoyalBlue,
              icon: Icons.ios_share_rounded,
            ),
            _PermissionTile(
              title: 'Direct SMS inbox access',
              description: 'Not requested. You keep control of which individual message you share.',
              status: 'Not requested',
              color: FinGrowColors.textSecondary,
              icon: Icons.sms_failed_outlined,
            ),
            _PermissionTile(
              title: 'Camera and photo library',
              description: 'Asked only when you scan a receipt or add an image document. Selected image bytes are encrypted before saving.',
              status: 'On use',
              color: FinGrowColors.primaryRoyalBlue,
              icon: Icons.camera_alt_outlined,
            ),
            _PermissionTile(
              title: 'Biometric unlock',
              description: 'Optional fingerprint-only (BIOMETRIC_STRONG) unlock per profile using Android Keystore hardware keys. Never stores your raw password.',
              status: 'Per profile',
              color: FinGrowColors.primaryRoyalBlue,
              icon: Icons.fingerprint_rounded,
            ),
            const SizedBox(height: 8),
            Text(
              'Notifications are filtered by exact supported app package names. Messages from other apps are discarded before parsing.',
              style: FinGrowTypography.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.title,
    required this.description,
    required this.status,
    required this.color,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String status;
  final Color color;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: FinGrowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: FinGrowTypography.headingSmall.copyWith(fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  status,
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(description, style: FinGrowTypography.bodySmall),
          if (actionLabel != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
