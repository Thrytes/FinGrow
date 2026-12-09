import '../../core/sync/vault_recovery.dart';
import '../../core/money/currencies.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database_providers.dart';
import '../../core/encryption/vault_credential_service.dart';
import '../../core/encryption/vault_backup_service.dart';
import '../../core/encryption/vault_backup_channel.dart';
import '../../core/native/biometric_keystore_channel.dart';
import '../../core/native/local_notifications.dart';
import '../../core/state/app_notifications_provider.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/sync/vault_auth_service.dart';
import '../../core/sync/vault_sync_service.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/portfolio_visual_theme.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/desktop_atmosphere.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showExportModal(BuildContext context, WidgetRef ref) {
    final passwordController = TextEditingController();
    showFinGrowBottomSheet(
      context: context,
      title: 'Export Encrypted Backup',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your backup file (.fgvault) will be strongly encrypted using AES-256-GCM authenticated cipher with your master password.',
              style: FinGrowTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            FinGrowTextField(
              controller: passwordController,
              label: 'CONFIRM MASTER PASSWORD',
              obscureText: true,
            ),
            const SizedBox(height: 20),
            FinGrowButton(
              text: 'Generate .fgvault Backup',
              onPressed: () async {
                final password = passwordController.text.trim();
                if (password.length < 8) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid master password'),
                    ),
                  );
                  return;
                }

                try {
                  final identity = await VaultCredentialService.identity();
                  final verified = await VaultCredentialService.verify(
                    password,
                  );
                  if (identity == null || verified == null) {
                    throw StateError('The master password is incorrect.');
                  }
                  final db = ref.read(databaseProvider);
                  final file = await VaultBackupService.exportBackup(
                    db: db,
                    masterPassword: password,
                    email: identity.email,
                    databaseKey: verified.databaseKey,
                  );
                  String? savedName;
                  try {
                    savedName = await VaultBackupChannel.save(
                      fileName: file.uri.pathSegments.last,
                      content: await file.readAsString(),
                    );
                  } finally {
                    if (await file.exists()) await file.delete();
                  }

                  if (context.mounted) {
                    if (savedName != null) Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          savedName == null
                              ? 'Backup export cancelled.'
                              : 'Encrypted backup saved as $savedName.',
                        ),
                        backgroundColor: FinGrowColors.primaryNavy,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Export failed: $e')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showRestoreModal(BuildContext context, WidgetRef ref) {
    final passwordController = TextEditingController();
    String? backupContent;
    String? backupName;
    bool isPicking = false;
    bool isRestoring = false;

    showFinGrowBottomSheet(
      context: context,
      title: 'Restore Encrypted Backup',
      child: StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a .fgvault file and enter the password used when it was created. Restoring replaces the records currently in this vault.',
                style: FinGrowTypography.bodySmall,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: isPicking
                    ? null
                    : () async {
                        setModalState(() => isPicking = true);
                        try {
                          final picked = await VaultBackupChannel.pick();
                          if (context.mounted && picked != null) {
                            setModalState(() {
                              backupContent = picked.content;
                              backupName = picked.name;
                            });
                          }
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Could not open backup: $error'),
                              ),
                            );
                          }
                        } finally {
                          if (context.mounted) {
                            setModalState(() => isPicking = false);
                          }
                        }
                      },
                icon: isPicking
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.folder_open_rounded),
                label: Text(backupName ?? 'Choose backup file'),
              ),
              if (backupContent != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Encrypted backup selected',
                  style: FinGrowTypography.caption.copyWith(
                    color: const Color(0xFF2E6F40),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FinGrowTextField(
                controller: passwordController,
                label: 'BACKUP PASSWORD',
                obscureText: true,
              ),
              const SizedBox(height: 20),
              FinGrowButton(
                text: isRestoring ? 'Restoring' : 'Verify & Restore Vault',
                isLoading: isRestoring,
                onPressed: backupContent == null || isRestoring
                    ? null
                    : () async {
                        final password = passwordController.text;
                        if (password.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Enter the backup password.'),
                            ),
                          );
                          return;
                        }
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Replace this vault?'),
                            content: const Text(
                              'The selected backup will replace all current records and documents in this local vault.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: FinGrowColors.danger,
                                ),
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Replace vault'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed != true || !context.mounted) return;

                        setModalState(() => isRestoring = true);
                        try {
                          final identity =
                              await VaultCredentialService.identity();
                          if (identity == null) {
                            throw StateError(
                              'No local vault identity was found.',
                            );
                          }
                          final session = ref.read(vaultSessionProvider);
                          final databaseKey = session.databaseKey;
                          if (databaseKey == null) {
                            throw StateError(
                              'Unlock the local vault before restoring.',
                            );
                          }
                          final db = ref.read(databaseProvider);
                          final count = await VaultBackupService.restoreBackup(
                            db: db,
                            fileContent: backupContent!,
                            masterPassword: password,
                            email: identity.email,
                            databaseKey: databaseKey,
                          );
                          final users = await db.select(db.users).get();
                          final profiles = await db.select(db.profiles).get();
                          if (users.isEmpty || profiles.isEmpty) {
                            throw StateError(
                              'The backup does not contain a vault profile.',
                            );
                          }
                          final user = users.first;
                          final profile = profiles.firstWhere(
                            (entry) => entry.userId == user.id,
                            orElse: () => profiles.first,
                          );
                          final preferences =
                              await (db.select(db.preferencesTable)..where(
                                    (row) =>
                                        row.activeProfileId.equals(profile.id),
                                  ))
                                  .getSingleOrNull();
                          final parsedAutoLock =
                              int.tryParse(
                                preferences?.autoLockMinutes ?? '',
                              ) ??
                              3;
                          ref
                              .read(vaultSessionProvider.notifier)
                              .unlock(
                                userId: user.id,
                                profileId: profile.id,
                                databaseKey: databaseKey,
                                userName: user.fullName,
                                profileName: profile.name,
                                autoLockMinutes:
                                    [1, 3, 5, 10, 30].contains(parsedAutoLock)
                                    ? parsedAutoLock
                                    : 3,
                                isPrivacyMaskActive: preferences?.privacyMode,
                              );

                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Vault restored with $count transactions.',
                                ),
                                backgroundColor: FinGrowColors.primaryNavy,
                              ),
                            );
                          }
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Restore failed: $error')),
                            );
                          }
                        } finally {
                          if (context.mounted) {
                            setModalState(() => isRestoring = false);
                          }
                        }
                      },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updatePref(
    WidgetRef ref, {
    int? autoLockMinutes,
    String? currency,
    bool? privacyMode,
    bool? notificationsEnabled,
    String? density,
    bool? localInsights,
    bool? ambientLight,
  }) async {
    final session = ref.read(vaultSessionProvider);
    final profileId = session.activeProfileId;
    if (profileId == null) return;

    if (privacyMode != null && privacyMode != session.isPrivacyMaskActive) {
      ref.read(vaultSessionProvider.notifier).togglePrivacyMask();
    }
    if (autoLockMinutes != null) {
      ref
          .read(vaultSessionProvider.notifier)
          .setAutoLockMinutes(autoLockMinutes);
    }

    try {
      await ref
          .read(vaultPreferencesServiceProvider)
          .update(
            profileId: profileId,
            autoLockMinutes: autoLockMinutes,
            privacyMode: privacyMode,
            currency: currency,
            notificationsEnabled: notificationsEnabled,
            density: density,
            localInsights: localInsights,
            ambientLight: ambientLight,
          );
    } catch (e) {
      if (ref.context.mounted) {
        ScaffoldMessenger.of(ref.context).showSnackBar(
          SnackBar(content: Text('Could not save preference: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoLockMinutes = ref.watch(
      vaultSessionProvider.select((s) => s.autoLockMinutes),
    );
    final privacyMode = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final fg = FinGrowPalette.of(context);
    final preferences = ref.watch(preferencesStreamProvider).value;
    final themeMode = ref.watch(themeModePreferenceProvider);
    final themeState = ref.watch(portfolioThemeStateProvider);

    final ambientLight = preferences?.ambientLight ?? true;
    final notifications = preferences?.notificationsEnabled ?? true;
    final density = preferences?.density ?? 'comfortable';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DesktopAtmosphere(
        child: SafeArea(
          child: Column(
            children: [
              const WorkspaceHeader(eyebrow: 'PREFERENCES', title: 'Settings'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        'DISPLAY & ATMOSPHERE',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: FinGrowColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 10),

                      FinGrowCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Ambient Glass Light',
                                        style: FinGrowTypography.headingSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Executive drifting light pools and caustic bands',
                                        style: FinGrowTypography.caption
                                            .copyWith(
                                              color:
                                                  FinGrowColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: ambientLight,
                                  activeColor: themeState.primaryAction,
                                  onChanged: (val) =>
                                      _updatePref(ref, ambientLight: val),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Appearance',
                                  style: FinGrowTypography.headingSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Match system or force light/dark theme',
                                  style: FinGrowTypography.caption.copyWith(
                                    color: fg.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: SegmentedButton<ThemeMode>(
                                    segments: const [
                                      ButtonSegment(
                                        value: ThemeMode.system,
                                        icon: Icon(
                                          Icons.brightness_auto_outlined,
                                        ),
                                        label: Text('Auto'),
                                      ),
                                      ButtonSegment(
                                        value: ThemeMode.light,
                                        icon: Icon(Icons.light_mode_outlined),
                                        label: Text('Light'),
                                      ),
                                      ButtonSegment(
                                        value: ThemeMode.dark,
                                        icon: Icon(Icons.dark_mode_outlined),
                                        label: Text('Dark'),
                                      ),
                                    ],
                                    selected: {themeMode},
                                    showSelectedIcon: false,
                                    onSelectionChanged: (val) {
                                      if (val.isNotEmpty) {
                                        ref
                                            .read(
                                              themeModePreferenceProvider
                                                  .notifier,
                                            )
                                            .setMode(val.first);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Display Density',
                                  style: FinGrowTypography.headingSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  density == 'comfortable'
                                      ? 'Comfortable padding'
                                      : 'Compact metrics',
                                  style: FinGrowTypography.caption.copyWith(
                                    color: fg.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: SegmentedButton<String>(
                                    segments: const [
                                      ButtonSegment(
                                        value: 'comfortable',
                                        label: Text('Comfort'),
                                      ),
                                      ButtonSegment(
                                        value: 'compact',
                                        label: Text('Compact'),
                                      ),
                                    ],
                                    selected: {density},
                                    showSelectedIcon: false,
                                    onSelectionChanged: (val) {
                                      if (val.isNotEmpty) {
                                        _updatePref(ref, density: val.first);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),


                      Text(
                        'SECURITY & PRIVACY',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: FinGrowColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 10),

                      FinGrowCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Auto-Lock Inactivity Timer',
                                        style: FinGrowTypography.headingSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Clears AES-256 database key from RAM',
                                        style: FinGrowTypography.caption
                                            .copyWith(
                                              color:
                                                  FinGrowColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                DropdownButton<int>(
                                  value:
                                      [
                                        1,
                                        3,
                                        5,
                                        10,
                                        30,
                                      ].contains(autoLockMinutes)
                                      ? autoLockMinutes
                                      : 3,
                                  underline: const SizedBox.shrink(),
                                  borderRadius: BorderRadius.circular(12),
                                  items: const [1, 3, 5, 10, 30]
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m,
                                          child: Text('$m min'),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      _updatePref(ref, autoLockMinutes: val);
                                    }
                                  },
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            DropdownButtonFormField<String>(
                              initialValue: preferences?.currency ?? 'INR',
                              decoration: const InputDecoration(
                                labelText: 'Default currency',
                              ),
                              items: currencyMenuItems,
                              onChanged: (code) =>
                                  _updatePref(ref, currency: code),
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Hide financial amounts',
                                        style: FinGrowTypography.headingSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Hides financial amounts across all screens',
                                        style: FinGrowTypography.caption
                                            .copyWith(
                                              color:
                                                  FinGrowColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: privacyMode,
                                  activeColor: themeState.primaryAction,
                                  onChanged: (val) =>
                                      _updatePref(ref, privacyMode: val),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Due Date Reminder Notifications',
                                        style: FinGrowTypography.headingSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Card balance due and document renewal alerts',
                                        style: FinGrowTypography.caption
                                            .copyWith(
                                              color:
                                                  FinGrowColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: notifications,
                                  activeColor: themeState.primaryAction,
                                  onChanged: (val) async {
                                    await _updatePref(
                                      ref,
                                      notificationsEnabled: val,
                                    );
                                    if (val) {
                                      await FinGrowLocalNotifications.requestPermission();
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),


                      Text(
                        'PORTABLE VAULT DATA',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: FinGrowColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 10),

                      FinGrowCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: fg.surfaceAlt,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: fg.border,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.file_download_outlined,
                                  color: fg.textPrimary,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                'Export Encrypted Backup (.fgvault)',
                                style: FinGrowTypography.headingSmall,
                              ),
                              subtitle: Text(
                                'Protected with AES-256-GCM and your master password',
                                style: FinGrowTypography.caption.copyWith(
                                  color: FinGrowColors.textSecondary,
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => _showExportModal(context, ref),
                            ),
                            const Divider(height: 12),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: fg.surfaceAlt,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: fg.border,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.file_upload_outlined,
                                  color: fg.textPrimary,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                'Restore from Backup',
                                style: FinGrowTypography.headingSmall,
                              ),
                              subtitle: Text(
                                'Import an encrypted vault backup from file',
                                style: FinGrowTypography.caption.copyWith(
                                  color: FinGrowColors.textSecondary,
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => _showRestoreModal(context, ref),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),


                      Text(
                        'CLOUD SYNC & ACCOUNT',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: fg.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 10),

                      _CloudSyncSettingsCard(themeState: themeState),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloudSyncSettingsCard extends ConsumerStatefulWidget {
  const _CloudSyncSettingsCard({required this.themeState});

  final PortfolioThemeState themeState;

  @override
  ConsumerState<_CloudSyncSettingsCard> createState() =>
      _CloudSyncSettingsCardState();
}

class _CloudSyncSettingsCardState
    extends ConsumerState<_CloudSyncSettingsCard> {
  bool _isSyncing = false;
  bool _isTesting = false;
  String? _statusMessage;

  Future<void> _syncNow() async {
    final key = ref.read(vaultSessionProvider).databaseKey;
    if (key == null) return;
    setState(() {
      _isSyncing = true;
      _statusMessage = null;
    });
    try {
      final changed = await VaultSyncService.synchronize(
        database: ref.read(databaseProvider),
        databaseKey: key,
      );
      ref.read(appNotificationsProvider.notifier).clearSyncError();
      if (!mounted) return;
      setState(() {
        _statusMessage = changed
            ? 'Encrypted snapshot synced with cloud.'
            : 'Already up to date with cloud.';
      });
    } catch (_) {

      if (!mounted) return;
      setState(() => _statusMessage = null);
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _statusMessage = null;
    });
    final health = await FinGrowBackendClient.checkHealth();
    if (!mounted) return;
    setState(() {
      _isTesting = false;
      _statusMessage = health.ok
          ? 'Connected successfully.'
          : 'Unable to reach server. Check your connection and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return FutureBuilder<BackendSyncCredentials?>(
      future: BackendSyncCredentials.read(),
      builder: (context, snapshot) {
        final creds = snapshot.data;
        final isLinked = creds != null;
        return FinGrowCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isLinked
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                    color: isLinked ? fg.success : fg.textSecondary,
                    size: 24,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLinked
                              ? 'Encrypted Cloud Sync Active'
                              : 'Offline Local-First Mode',
                          style: FinGrowTypography.headingSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isLinked
                              ? 'Linked to ${creds.email.isNotEmpty ? creds.email : creds.userId} (rev ${creds.revision})'
                              : 'Sign in online from the Unlock screen to sync across Desktop and Mobile.',
                          style: FinGrowTypography.caption.copyWith(
                            color: fg.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _statusMessage!,
                  style: FinGrowTypography.caption.copyWith(
                    color: _statusMessage!.startsWith('Unable to reach')
                        ? fg.danger
                        : fg.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              ValueListenableBuilder<VaultSyncStatus>(
                valueListenable: VaultSyncService.statusNotifier,
                builder: (context, syncStatus, _) {
                  if (syncStatus.state != 'error' ||
                      syncStatus.message == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: fg.dangerLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: fg.dangerBorder),
                      ),
                      child: Text(
                        syncStatus.message!,
                        style: FinGrowTypography.caption.copyWith(
                          color: fg.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (isLinked) ...[
                    Expanded(
                      child: FinGrowButton(
                        text: 'Sync Now',
                        isLoading: _isSyncing,
                        height: 40,
                        onPressed: _syncNow,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FinGrowButton(
                      text: 'Ping Server',
                      variant: FinGrowButtonVariant.secondary,
                      isLoading: _isTesting,
                      height: 40,
                      onPressed: _testConnection,
                    ),
                  ),
                ],
              ),
              if (isLinked) ...[
                const Divider(height: 22),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.fingerprint_rounded, color: fg.primary),
                  title: Text(
                    'Fingerprint Unlock (This Profile)',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Opt-in Android Keystore BIOMETRIC_STRONG protection',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showBiometricModal(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.verified_user_outlined,
                    color: fg.primary,
                  ),
                  title: Text(
                    'Two-Factor Authentication (2FA)',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Authenticator app (TOTP), Email OTP & 10 backup codes',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showTwoFactorModal(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_reset_rounded, color: fg.primary),
                  title: Text(
                    'Change Master Password',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Rekeys local SQLCipher DB, documents & sync key',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showChangePasswordModal(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.key_outlined, color: fg.primary),
                  title: Text(
                    'Recovery Key Backup',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Generate a recovery key for offline password reset on this device',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showRecoveryKeyModal(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.devices_rounded, color: fg.primary),
                  title: Text(
                    'Active Device Sessions',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Inspect signed-in devices, refresh token or revoke access',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showSessionsModal(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.download_for_offline_outlined,
                    color: fg.primary,
                  ),
                  title: Text(
                    'Export Cloud Account Data',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Copy cloud account, profile & consent metadata (/v1/auth/export)',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _exportCloudData(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.gpp_bad_outlined, color: fg.warning),
                  title: Text(
                    'Withdraw Privacy & AI Consent',
                    style: FinGrowTypography.headingSmall.copyWith(
                      color: fg.warning,
                    ),
                  ),
                  subtitle: Text(
                    'Revokes cloud sync & AI consent while keeping local vault',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  onTap: () => _confirmWithdrawConsent(context, creds),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout_rounded, color: fg.warning),
                  title: Text(
                    'Sign out of cloud account',
                    style: FinGrowTypography.headingSmall.copyWith(
                      color: fg.warning,
                    ),
                  ),
                  onTap: () async {
                    await VaultAuthService.signOut(
                      sessionNotifier: ref.read(vaultSessionProvider.notifier),
                    );
                    if (context.mounted) context.go('/unlock');
                  },
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: fg.danger,
                  ),
                  title: Text(
                    'Delete account & all cloud data',
                    style: FinGrowTypography.headingSmall.copyWith(
                      color: fg.danger,
                    ),
                  ),
                  subtitle: Text(
                    'Permanently erases cloud snapshots, documents & local vault',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  onTap: () => _confirmDeleteAccount(context, creds),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _showTwoFactorModal(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    final fg = FinGrowPalette.of(context);
    Map<String, dynamic>? status;
    try {
      status = await FinGrowBackendClient.getTwoFactorStatus(creds.accessToken);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to load 2FA status: $e')),
        );
      }
      return;
    }
    if (!context.mounted) return;

    final enabled = status['enabled'] == true;
    final codeController = TextEditingController();
    Map<String, dynamic>? setupData;
    bool emailOtp = true;
    bool busy = false;
    String? errorMsg;

    if (!enabled) {
      try {
        setupData = await FinGrowBackendClient.setupTwoFactor(
          creds.accessToken,
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unable to start 2FA setup: $e')),
          );
        }
        return;
      }
    }
    if (!context.mounted) return;

    await showFinGrowBottomSheet(
      context: context,
      title: enabled ? '2FA Protection Active' : 'Enable 2FA Authenticator',
      child: StatefulBuilder(
        builder: (context, setModalState) {
          final secret = setupData?['secret']?.toString() ?? '';
          final backupCodes = (setupData?['backupCodes'] as List? ?? const [])
              .map((e) => e.toString())
              .toList();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (enabled) ...[
                  Text(
                    'Authenticator TOTP: ${status!['totpEnabled'] == true ? 'Enabled' : 'Off'}\n'
                    'Email OTP: ${status['emailOtpEnabled'] == true ? 'Enabled' : 'Off'}\n'
                    'Remaining backup codes: ${status['remainingBackupCodes'] ?? 0}',
                    style: FinGrowTypography.bodySmall.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FinGrowTextField(
                    controller: codeController,
                    label: 'ENTER 2FA OR BACKUP CODE TO DISABLE',
                    hintText: '6-digit code',
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FinGrowButton(
                    text: 'Regenerate 10 Backup Codes',
                    variant: FinGrowButtonVariant.secondary,
                    isLoading: busy,
                    onPressed: () async {
                      setModalState(() {
                        busy = true;
                        errorMsg = null;
                      });
                      try {
                        final codes =
                            await FinGrowBackendClient.regenerateBackupCodes(
                              token: creds.accessToken,
                              twoFactorCode: codeController.text.trim(),
                            );
                        if (!context.mounted) return;
                        await showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('New 10 Backup Codes'),
                            content: SelectableText(codes.join('\n')),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        );
                        setModalState(() => busy = false);
                      } catch (e) {
                        setModalState(() {
                          errorMsg = e is StateError ? e.message : e.toString();
                          busy = false;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  FinGrowButton(
                    text: 'Disable 2FA',
                    isLoading: busy,
                    onPressed: () async {
                      setModalState(() {
                        busy = true;
                        errorMsg = null;
                      });
                      try {
                        await FinGrowBackendClient.disableTwoFactor(
                          token: creds.accessToken,
                          twoFactorCode: codeController.text.trim(),
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Two-factor authentication disabled.',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        setModalState(() {
                          errorMsg = e is StateError ? e.message : e.toString();
                          busy = false;
                        });
                      }
                    },
                  ),
                ] else ...[
                  Text(
                    'Add this key to Google Authenticator or Authy, save your 10 backup codes, and enter the 6-digit code below:',
                    style: FinGrowTypography.bodySmall.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: secret));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Authenticator key copied'),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: fg.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: fg.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              secret,
                              style: FinGrowTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(Icons.copy_rounded, size: 16, color: fg.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Backup codes: ${backupCodes.join('  ')}',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: emailOtp,
                    onChanged: (v) => setModalState(() => emailOtp = v),
                    title: Text(
                      'Also allow Email OTP',
                      style: FinGrowTypography.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FinGrowTextField(
                    controller: codeController,
                    label: '6-DIGIT AUTHENTICATOR CODE',
                    hintText: 'Optional if Email OTP is on',
                    keyboardType: TextInputType.number,
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FinGrowButton(
                    text: 'Enable 2FA',
                    isLoading: busy,
                    onPressed: () async {
                      setModalState(() {
                        busy = true;
                        errorMsg = null;
                      });
                      try {
                        await FinGrowBackendClient.enableTwoFactor(
                          token: creds.accessToken,
                          secret: secret,
                          totpCode: codeController.text.trim().isEmpty
                              ? null
                              : codeController.text.trim(),
                          emailOtpEnabled: emailOtp,
                          backupCodes: backupCodes,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Two-factor authentication enabled!',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        setModalState(() {
                          errorMsg = e is StateError ? e.message : e.toString();
                          busy = false;
                        });
                      }
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showBiometricModal(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    final profileId = ref.read(activeProfileIdProvider) ?? creds.profileId;
    final dbKey = ref.read(vaultSessionProvider).databaseKey;
    if (dbKey == null) return;
    final hasHw = await BiometricKeystoreChannel.isFingerprintAvailable();
    final enrolled = await BiometricKeystoreChannel.isProfileEnrolled(
      profileId,
    );
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fingerprint Unlock'),
        content: Text(
          !hasHw
              ? 'Strong fingerprint hardware (BIOMETRIC_STRONG) is unavailable on this device. Master password remains required.'
              : enrolled
              ? 'Fingerprint unlock is active for this profile via Android Keystore hardware-backed keys.'
              : 'Bind a Keystore hardware key to your fingerprint for this profile. Your raw password is never stored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          if (enrolled)
            TextButton(
              onPressed: () async {
                await BiometricKeystoreChannel.clearProfile(profileId);
                try {
                  final device = await FinGrowBackendClient.deviceMeta();
                  await FinGrowBackendClient.setProfileBiometrics(
                    token: creds.accessToken,
                    profileId: profileId,
                    enabled: false,
                    deviceId: device['deviceId'],
                  );
                } catch (_) {}
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Disable'),
            )
          else if (hasHw)
            FilledButton(
              onPressed: () async {
                final ok = await BiometricKeystoreChannel.enrollProfile(
                  profileId: profileId,
                  databaseKeyHex: dbKey,
                );
                if (ok) {
                  try {
                    final device = await FinGrowBackendClient.deviceMeta();
                    await FinGrowBackendClient.setProfileBiometrics(
                      token: creds.accessToken,
                      profileId: profileId,
                      enabled: true,
                      deviceId: device['deviceId'],
                    );
                  } catch (_) {}
                }
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Fingerprint unlock enabled for this profile.'
                            : 'Fingerprint enrollment cancelled.',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Enable Fingerprint'),
            ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordModal(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    final currentCtrl = TextEditingController();
    final nextCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    var busy = false;
    String? err;
    await showFinGrowBottomSheet(
      context: context,
      title: 'Change Master Password',
      child: StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FinGrowTextField(
                controller: currentCtrl,
                label: 'CURRENT PASSWORD',
                obscureText: true,
              ),
              const SizedBox(height: 12),
              FinGrowTextField(
                controller: nextCtrl,
                label: 'NEW PASSWORD (8+ CHARS)',
                obscureText: true,
              ),
              const SizedBox(height: 12),
              FinGrowTextField(
                controller: codeCtrl,
                label: '2FA CODE (IF 2FA ENABLED)',
                hintText: '6-digit or backup code',
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(
                  err!,
                  style: TextStyle(color: FinGrowPalette.of(context).danger),
                ),
              ],
              const SizedBox(height: 16),
              FinGrowButton(
                text: 'Rekey Vault & Update Password',
                isLoading: busy,
                onPressed: () async {
                  setModalState(() {
                    busy = true;
                    err = null;
                  });
                  try {
                    await VaultAuthService.changePassword(
                      currentPassword: currentCtrl.text,
                      newPassword: nextCtrl.text,
                      twoFactorCode: codeCtrl.text.trim().isEmpty
                          ? null
                          : codeCtrl.text.trim(),
                      sessionNotifier: ref.read(vaultSessionProvider.notifier),
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Master password & vault key updated.'),
                        ),
                      );
                    }
                  } catch (e) {
                    setModalState(() {
                      busy = false;
                      err = e is StateError ? e.message : '$e';
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showRecoveryKeyModal(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    final recoveryKey = FinGrowBackendClient.generateRecoveryKey();
    final passCtrl = TextEditingController();
    var busy = false;
    String? err;
    await showFinGrowBottomSheet(
      context: context,
      title: 'Recovery Key Backup',
      child: StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Save this 256-bit key in a password manager or offline note before wrapping:',
              ),
              const SizedBox(height: 10),
              SelectableText(
                recoveryKey,
                style: FinGrowTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              FinGrowTextField(
                controller: passCtrl,
                label: 'CONFIRM MASTER PASSWORD TO WRAP',
                obscureText: true,
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(
                  err!,
                  style: TextStyle(color: FinGrowPalette.of(context).danger),
                ),
              ],
              const SizedBox(height: 14),
              FinGrowButton(
                text: 'Enable recovery key',
                isLoading: busy,
                onPressed: () async {
                  setModalState(() {
                    busy = true;
                    err = null;
                  });
                  try {
                    final mat = await VaultCredentialService.verify(
                      passCtrl.text,
                    );
                    if (mat == null) {
                      throw StateError('Master password is incorrect.');
                    }
                    await VaultRecovery.enroll(
                      creds.email,
                      passCtrl.text,
                      creds.accessToken,
                      recoveryKey: recoveryKey,
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Recovery key backup saved safely.'),
                        ),
                      );
                    }
                  } catch (e) {
                    setModalState(() {
                      busy = false;
                      err = e is StateError ? e.message : '$e';
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSessionsModal(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    List<Map<String, dynamic>> sessions = const [];
    String? err;
    try {
      sessions = await FinGrowBackendClient.listSessions(creds.accessToken);
    } catch (e) {
      err = e is StateError ? e.message : '$e';
    }
    if (!context.mounted) return;
    await showFinGrowBottomSheet(
      context: context,
      title: 'Active Device Sessions',
      child: StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (err != null) Text(err),
              for (final s in sessions)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${s['deviceName'] ?? 'Device'} (${s['platform'] ?? 'unknown'})',
                  ),
                  subtitle: Text(
                    s['current'] == true
                        ? 'Current session'
                        : 'Last used: ${s['lastUsedAt'] ?? ''}',
                  ),
                  trailing: s['current'] == true
                      ? TextButton(
                          onPressed: () async {
                            final next =
                                await FinGrowBackendClient.refreshToken(
                                  creds.accessToken,
                                );
                            if (next != null) {
                              await BackendSyncCredentials.update(
                                creds.copyWith(accessToken: next),
                              );
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Refresh'),
                        )
                      : TextButton(
                          onPressed: () async {
                            await FinGrowBackendClient.revokeSession(
                              token: creds.accessToken,
                              sessionId: s['id'].toString(),
                            );
                            setModalState(() {
                              sessions = sessions
                                  .where((item) => item['id'] != s['id'])
                                  .toList();
                            });
                          },
                          child: const Text('Revoke'),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportCloudData(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    try {
      final data = await FinGrowBackendClient.exportAccountData(
        creds.accessToken,
      );
      await Clipboard.setData(ClipboardData(text: jsonEncode(data)));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cloud account metadata copied to clipboard (JSON).'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  Future<void> _confirmWithdrawConsent(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Withdraw consent?'),
        content: const Text(
          'This withdraws cloud sync & AI processing consent on the backend and signs out of cloud sync while keeping your local encrypted vault intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await FinGrowBackendClient.withdrawConsent(creds.accessToken);
      await VaultAuthService.signOut(
        sessionNotifier: ref.read(vaultSessionProvider.notifier),
      );
      if (context.mounted) context.go('/unlock');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not withdraw consent: $e')),
        );
      }
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    BackendSyncCredentials creds,
  ) async {
    final fg = FinGrowPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Permanently delete account?'),
        content: const Text(
          'This will permanently erase your FinGrow cloud account, all synced profiles, encrypted snapshots, cloud documents, and your local device vault. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: fg.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete forever'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await FinGrowBackendClient.deleteAccount(creds.accessToken);
      await VaultAuthService.signOut(
        sessionNotifier: ref.read(vaultSessionProvider.notifier),
        wipeLocalVault: true,
      );
      if (context.mounted) context.go('/onboarding');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not delete account: $e')));
      }
    }
  }
}
