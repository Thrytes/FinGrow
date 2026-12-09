import '../../core/money/currencies.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/native/external_link_channel.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/sync/vault_auth_service.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';
import '../search/local_search_sheet.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  void _showAddProfileModal(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final otpController = TextEditingController();
    String selectedKind = 'personal';
    String selectedCurrency = 'INR';
    String? challengeId;
    bool busy = false;
    String? errorMsg;

    showFinGrowBottomSheet(
      context: context,
      title: 'Add Vault Profile',
      child: StatefulBuilder(
        builder: (context, setModalState) {
          final fg = FinGrowPalette.of(context);
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profiles separate personal, household, or business ledgers under the same encrypted vault.',
                  style: FinGrowTypography.bodySmall.copyWith(
                    color: fg.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                FinGrowTextField(
                  controller: nameController,
                  label: 'PROFILE NAME',
                  hintText: 'e.g. Business, Household, Freelance',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedKind,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: fg.surfaceAlt,
                          labelText: 'TYPE',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'personal',
                            child: Text('Personal'),
                          ),
                          DropdownMenuItem(
                            value: 'household',
                            child: Text('Household'),
                          ),
                          DropdownMenuItem(
                            value: 'business',
                            child: Text('Business'),
                          ),
                        ],
                        onChanged: challengeId != null
                            ? null
                            : (val) {
                                if (val != null) {
                                  setModalState(() => selectedKind = val);
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCurrency,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: fg.surfaceAlt,
                          labelText: 'CURRENCY',
                        ),
                        items: currencyMenuItems,
                        onChanged: challengeId != null
                            ? null
                            : (val) {
                                if (val != null) {
                                  setModalState(() => selectedCurrency = val);
                                }
                              },
                      ),
                    ),
                  ],
                ),
                if (challengeId != null) ...[
                  const SizedBox(height: 14),
                  FinGrowTextField(
                    controller: otpController,
                    label: 'EMAIL VERIFICATION CODE',
                    hintText: 'Enter 6-digit code sent to your email',
                    keyboardType: TextInputType.number,
                  ),
                ],
                if (errorMsg != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorMsg!,
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FinGrowButton(
                  text: challengeId == null
                      ? 'Create Profile'
                      : 'Verify & Create Profile',
                  isLoading: busy,
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.length < 2) {
                      setModalState(
                        () => errorMsg = 'Enter a profile name (min 2 chars).',
                      );
                      return;
                    }
                    final userId = ref.read(vaultSessionProvider).activeUserId;
                    if (userId == null) return;

                    setModalState(() {
                      busy = true;
                      errorMsg = null;
                    });

                    try {
                      final creds = await BackendSyncCredentials.read();
                      if (creds != null && creds.email.isNotEmpty) {
                        if (challengeId == null) {
                          try {
                            final ch =
                                await FinGrowBackendClient.requestProfileOtp(
                                  token: creds.accessToken,
                                  email: creds.email,
                                  profileName: name,
                                  profileKind: selectedKind,
                                  currency: selectedCurrency,
                                );
                            setModalState(() {
                              challengeId = ch.challengeId;
                              busy = false;
                            });
                            return;
                          } catch (_) {

                          }
                        } else {
                          final code = otpController.text.trim();
                          if (!RegExp(r'^\d{6}$').hasMatch(code)) {
                            setModalState(() {
                              errorMsg = 'Enter the 6-digit verification code.';
                              busy = false;
                            });
                            return;
                          }
                          final remoteSession =
                              await FinGrowBackendClient.verifyProfileOtp(
                                token: creds.accessToken,
                                challengeId: challengeId!,
                                email: creds.email,
                                code: code,
                              );
                          final createdRemote = remoteSession.profiles.last;
                          final newProfile = await ref
                              .read(ledgerServiceProvider)
                              .createProfile(
                                id: createdRemote.id,
                                userId: userId,
                                name: createdRemote.name,
                                kind: createdRemote.kind,
                                baseCurrency: createdRemote.currency,
                              );
                          await BackendSyncCredentials.update(
                            creds.copyWith(
                              accessToken: remoteSession.accessToken,
                              profiles: remoteSession.profiles
                                  .map(
                                    (p) => BackendSyncProfileMeta(
                                      id: p.id,
                                      name: p.name,
                                      kind: p.kind,
                                      currency: p.currency,
                                      syncSalt: p.syncSalt,
                                    ),
                                  )
                                  .toList(),
                            ),
                          );
                          ref
                              .read(vaultSessionProvider.notifier)
                              .switchProfile(
                                profileId: newProfile.id,
                                profileName: newProfile.name,
                              );
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Created & synced profile "${newProfile.name}".',
                                ),
                                backgroundColor: fg.primary,
                              ),
                            );
                          }
                          return;
                        }
                      }


                      final newProfile = await ref
                          .read(ledgerServiceProvider)
                          .createProfile(
                            userId: userId,
                            name: name,
                            kind: selectedKind,
                            baseCurrency: selectedCurrency,
                          );
                      ref
                          .read(vaultSessionProvider.notifier)
                          .switchProfile(
                            profileId: newProfile.id,
                            profileName: newProfile.name,
                          );
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Switched to profile "$name".'),
                            backgroundColor: fg.primary,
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
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showProfilePicker(
    BuildContext context,
    WidgetRef ref,
    List<Profile> profiles,
    String activeProfileId,
  ) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Switch Profile',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in profiles) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: p.id == activeProfileId
                        ? FinGrowPalette.of(context).primary
                        : FinGrowPalette.of(context).surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      p.name.isNotEmpty ? p.name[0].toUpperCase() : 'P',
                      style: TextStyle(
                        color: p.id == activeProfileId
                            ? FinGrowPalette.of(context).textOnAccent
                            : FinGrowPalette.of(context).textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  p.name,
                  style: FinGrowTypography.headingSmall.copyWith(
                    fontWeight: p.id == activeProfileId
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  p.kind.toUpperCase(),
                  style: FinGrowTypography.caption.copyWith(
                    color: FinGrowPalette.of(context).textSecondary,
                  ),
                ),
                trailing: p.id == activeProfileId
                    ? Icon(
                        Icons.check_rounded,
                        color: FinGrowPalette.of(context).primary,
                      )
                    : null,
                onTap: () {
                  ref
                      .read(vaultSessionProvider.notifier)
                      .switchProfile(profileId: p.id, profileName: p.name);
                  Navigator.pop(context);
                },
              ),
              const Divider(height: 1),
            ],
            const SizedBox(height: 14),
            FinGrowButton(
              text: '+ Add New Profile',
              onPressed: () {
                Navigator.pop(context);
                _showAddProfileModal(context, ref);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final fg = FinGrowPalette.of(context);
    bool wipeLocal = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Sign out of FinGrow?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Signing out disconnects your online cloud session on this device.',
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: wipeLocal,
                onChanged: (v) => setDialogState(() => wipeLocal = v ?? false),
                title: Text(
                  'Also remove local encrypted vault from this device',
                  style: FinGrowTypography.bodySmall.copyWith(
                    color: fg.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: fg.danger),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await VaultAuthService.signOut(
      sessionNotifier: ref.read(vaultSessionProvider.notifier),
      wipeLocalVault: wipeLocal,
    );
    if (context.mounted) {
      context.go(wipeLocal ? '/onboarding' : '/unlock');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fg = FinGrowPalette.of(context);
    final activeUserName = ref.watch(
      vaultSessionProvider.select((s) => s.activeUserName),
    );
    final activeProfileName = ref.watch(
      vaultSessionProvider.select((s) => s.activeProfileName),
    );
    final activeProfileId = ref.watch(activeProfileIdProvider);
    final documentCount = ref.watch(documentsStreamProvider).value?.length ?? 0;
    final pendingCount =
        ref.watch(notificationCandidatesStreamProvider).value?.length ?? 0;
    final profiles = ref.watch(profilesStreamProvider).value ?? [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            const WorkspaceHeader(eyebrow: 'WORKSPACE', title: 'More'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    FutureBuilder<BackendSyncCredentials?>(
                      future: BackendSyncCredentials.read(),
                      builder: (context, snapshot) {
                        final isCloudLinked = snapshot.data != null;
                        return FinGrowCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: fg.primarySoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: fg.primary,
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    activeUserName.isNotEmpty
                                        ? activeUserName[0].toUpperCase()
                                        : 'U',
                                    style: FinGrowTypography.headingMedium
                                        .copyWith(
                                          color: fg.primaryText,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      activeUserName,
                                      style: FinGrowTypography.headingSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: isCloudLinked
                                                ? fg.success
                                                : fg.textMuted,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            '$activeProfileName · ${isCloudLinked ? 'Cloud Synced' : 'Local Private Vault'}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: FinGrowTypography.caption
                                                .copyWith(
                                                  color: fg.textSecondary,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.swap_horiz_rounded),
                                tooltip: 'Switch profile',
                                onPressed: () => _showProfilePicker(
                                  context,
                                  ref,
                                  profiles,
                                  activeProfileId ?? '',
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'WORKSPACE MODULES',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: fg.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.trending_up_rounded,
                      title: 'Grow',
                      subtitle: 'Freedom plan, goals and valuations',
                      onTap: () => context.push('/grow'),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.shield_outlined,
                      title: 'Documents',
                      subtitle: 'Policies, statements and files',
                      badge: documentCount > 0 ? '$documentCount' : null,
                      onTap: () => context.push('/documents'),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'Insights',
                      subtitle: 'Spending trends and AI insights',
                      onTap: () => context.push('/insights'),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.group_outlined,
                      title: 'Split expenses',
                      subtitle: 'Shared bills and settlements',
                      onTap: () => context.push('/split'),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'DEVICE TOOLS',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: fg.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.search_rounded,
                      title: 'Search',
                      subtitle: 'Find accounts, cards, activity and documents',
                      onTap: () => showLocalSearchSheet(context),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.inbox_outlined,
                      title: 'Capture Inbox',
                      subtitle: 'Review detected transactions',
                      badge: pendingCount > 0 ? '$pendingCount' : null,
                      onTap: () => context.push('/capture-inbox'),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.document_scanner_outlined,
                      title: 'Receipt scanner',
                      subtitle: 'Scan a receipt with OCR & AI extraction',
                      onTap: () => context.push('/receipt-scanner'),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'SECURITY & ACCOUNT',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: fg.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      subtitle: 'Display, cloud sync, privacy and backup',
                      onTap: () => context.push('/settings'),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.lock_person_outlined,
                      title: 'Privacy & permissions',
                      subtitle: 'Notification listener and SMS access',
                      onTap: () => context.push('/permissions'),
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.lock_outline_rounded,
                      title: 'Lock vault',
                      subtitle: 'Lock FinGrow immediately on this device',
                      onTap: () {
                        ref.read(vaultSessionProvider.notifier).lock();
                        context.go('/unlock');
                      },
                    ),
                    _buildNavigationItem(
                      fg: fg,
                      icon: Icons.logout_rounded,
                      title: 'Sign out',
                      subtitle: 'Disconnect cloud session or switch account',
                      titleColor: fg.danger,
                      onTap: () => _confirmSignOut(context, ref),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Made by Thrytes',
                            style: FinGrowTypography.caption.copyWith(
                              color: fg.textMuted,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: 'Thrytes on GitHub',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () => ExternalLinkChannel.open(
                                ExternalLinkChannel.thrytesGithubUrl,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Image.asset(
                                  'assets/brand/github_mark.png',
                                  width: 18,
                                  height: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required FinGrowPalette fg,
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: FinGrowCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: fg.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: fg.border, width: 1),
              ),
              child: Icon(icon, color: titleColor ?? fg.textPrimary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FinGrowTypography.headingSmall.copyWith(
                      color: titleColor ?? fg.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: fg.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: fg.primary.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  badge,
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: fg.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(Icons.chevron_right_rounded, color: fg.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
