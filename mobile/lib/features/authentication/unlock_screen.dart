import '../../core/sync/vault_recovery.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/encryption/vault_credential_service.dart';
import '../../core/native/biometric_keystore_channel.dart';
import '../../core/state/feature_permission_service.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/sync/vault_auth_service.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _twoFactorController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _checkingVault = true;
  bool _hasLocalVault = false;
  bool _onlineSignInMode = false;
  bool _needsTwoFactor = false;
  bool _twoFactorEmailOtpEnabled = false;
  String? _twoFactorChallengeId;
  VaultIdentity? _localIdentity;
  String? _errorMessage;
  bool _biometricAvailable = false;
  String? _biometricProfileId;

  @override
  void initState() {
    super.initState();
    _loadLocalIdentity();
  }

  Future<void> _loadLocalIdentity() async {
    final identity = await VaultCredentialService.identity();
    bool canBio = false;
    String? bioProfileId;
    try {
      final creds = await BackendSyncCredentials.read();
      bioProfileId = creds?.profileId;
      if (identity != null && bioProfileId != null && bioProfileId.isNotEmpty) {
        final hasStrongFp =
            await BiometricKeystoreChannel.isFingerprintAvailable();
        final enrolledLocally =
            await BiometricKeystoreChannel.isProfileEnrolled(bioProfileId);
        canBio = hasStrongFp && enrolledLocally;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _localIdentity = identity;
      _hasLocalVault = identity != null;
      _onlineSignInMode = identity == null;
      _biometricAvailable = canBio && identity != null;
      _biometricProfileId = bioProfileId;
      if (identity != null && identity.email.isNotEmpty) {
        _emailController.text = identity.email;
      }
      _checkingVault = false;
    });
  }

  Future<void> _handleBiometricUnlock() async {
    final profileId = _biometricProfileId;
    if (profileId == null || profileId.isEmpty) {
      setState(
        () => _errorMessage = 'Fingerprint unlock is not enabled for this profile. Enter your master password.',
      );
      return;
    }
    final allowed = await FeaturePermissionService.ensureConsent(
      context,
      FinGrowFeature.biometrics,
    );
    if (!allowed || !mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final creds = await BackendSyncCredentials.read();
      if (creds != null) {
        try {
          final remoteBio = await FinGrowBackendClient.getProfileBiometrics(
            token: creds.accessToken,
            profileId: profileId,
          );
          if (remoteBio['enabled'] == false) {
            await BiometricKeystoreChannel.clearProfile(profileId);
            if (mounted) {
              setState(() {
                _biometricAvailable = false;
                _errorMessage = 'Fingerprint unlock was disabled for this profile. Enter your master password.';
              });
            }
            return;
          }
        } catch (_) {

        }
      }
      final databaseKey = await BiometricKeystoreChannel.authenticateProfile(
        profileId,
      );
      if (!mounted) return;
      if (databaseKey == null) {
        setState(
          () => _errorMessage = 'Fingerprint verification failed or was cancelled. Enter your master password.',
        );
        return;
      }
      final unlocked = await VaultAuthService.unlockWithBiometricKey(
        databaseKey: databaseKey,
        expectedProfileId: profileId,
        sessionNotifier: ref.read(vaultSessionProvider.notifier),
      );
      if (!unlocked && mounted) {
        setState(
          () => _errorMessage = 'Profile biometric key did not unlock this vault. Enter your master password.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Fingerprint hardware unavailable. Enter your master password.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _twoFactorController.dispose();
    super.dispose();
  }

  Future<void> _handleUnlockOrSignIn() async {
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your master password.');
      return;
    }

    if (_onlineSignInMode) {
      final email = _emailController.text.trim().toLowerCase();
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
        setState(() => _errorMessage = 'Enter a valid email address.');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_onlineSignInMode) {
        final result = await VaultAuthService.signInOnline(
          email: _emailController.text.trim().toLowerCase(),
          password: password,
          twoFactorCode: _needsTwoFactor
              ? _twoFactorController.text.trim()
              : null,
          twoFactorChallengeId: _twoFactorChallengeId,
          sessionNotifier: ref.read(vaultSessionProvider.notifier),
        );
        if (!mounted) return;
        if (result.twoFactorRequired) {
          setState(() {
            _needsTwoFactor = true;
            _twoFactorEmailOtpEnabled = result.emailOtpEnabled;
            _twoFactorChallengeId =
                result.twoFactorChallengeId ?? _twoFactorChallengeId;
            _errorMessage =
                result.error ??
                'Enter your 6-digit Authenticator code or backup code.';
          });
          return;
        }
      } else {
        final unlocked = await VaultAuthService.unlockLocalVault(
          password: password,
          sessionNotifier: ref.read(vaultSessionProvider.notifier),
        );
        if (!mounted) return;
        if (!unlocked) {
          setState(
            () => _errorMessage = 'That password did not unlock this vault.',
          );
          return;
        }
      }
    } catch (error) {
      ref.read(vaultSessionProvider.notifier).lock();
      if (mounted) {
        setState(
          () => _errorMessage = error is StateError
              ? error.message
              : error.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: fg.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _checkingVault
                  ? Center(child: CircularProgressIndicator(color: fg.primary))
                  : Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/brand/fingrow_logo.png',
                              width: 84,
                              height: 84,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _onlineSignInMode
                                  ? 'Sign in to FinGrow'
                                  : 'Unlock FinGrow',
                              style: FinGrowTypography.displayLarge.copyWith(
                                fontSize: 26,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _onlineSignInMode
                                  ? 'Sign in with your FinGrow account to sync your encrypted vault.'
                                  : _localIdentity != null
                                  ? '${_localIdentity!.userName} (${_localIdentity!.email})'
                                  : 'Your encrypted vault stays on this device.',
                              textAlign: TextAlign.center,
                              style: FinGrowTypography.bodySmall.copyWith(
                                color: fg.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 24),

                            FinGrowCard(
                              child: Column(
                                children: [
                                  if (_onlineSignInMode) ...[
                                    FinGrowTextField(
                                      controller: _emailController,
                                      label: 'EMAIL ADDRESS',
                                      hintText: 'you@example.com',
                                      keyboardType: TextInputType.emailAddress,
                                      prefixIcon: Icon(
                                        Icons.mail_outline_rounded,
                                        color: fg.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  FinGrowTextField(
                                    controller: _passwordController,
                                    label: 'MASTER PASSWORD',
                                    hintText: 'Enter your master password',
                                    obscureText: !_isPasswordVisible,
                                    autofocus: !_onlineSignInMode,
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      color: fg.textSecondary,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: fg.textSecondary,
                                      ),
                                      onPressed: () => setState(
                                        () => _isPasswordVisible =
                                            !_isPasswordVisible,
                                      ),
                                    ),
                                    onSubmitted: (_) => _handleUnlockOrSignIn(),
                                  ),
                                  if (_needsTwoFactor) ...[
                                    const SizedBox(height: 16),
                                    FinGrowTextField(
                                      controller: _twoFactorController,
                                      label: '2FA CODE OR BACKUP CODE',
                                      hintText: '6-digit code',
                                      keyboardType: TextInputType.text,
                                      prefixIcon: Icon(
                                        Icons.verified_user_outlined,
                                        color: fg.textSecondary,
                                      ),
                                      onSubmitted: (_) =>
                                          _handleUnlockOrSignIn(),
                                    ),
                                    if (_twoFactorEmailOtpEnabled)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton(
                                          onPressed: _isLoading
                                              ? null
                                              : () async {
                                                  final r =
                                                      await FinGrowBackendClient.signInWithPassword(
                                                        email: _emailController
                                                            .text
                                                            .trim()
                                                            .toLowerCase(),
                                                        password:
                                                            _passwordController
                                                                .text,
                                                        requestEmailOtp: true,
                                                      );
                                                  if (!mounted) return;
                                                  setState(() {
                                                    _twoFactorChallengeId =
                                                        r.twoFactorChallengeId ??
                                                        _twoFactorChallengeId;
                                                    _errorMessage =
                                                        r.error ??
                                                        'Email OTP requested.';
                                                  });
                                                },
                                          child: const Text(
                                            'Send Email OTP instead',
                                          ),
                                        ),
                                      ),
                                  ],
                                  if (_errorMessage != null) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: fg.dangerLight,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: fg.dangerBorder,
                                        ),
                                      ),
                                      child: Text(
                                        _errorMessage!,
                                        style: FinGrowTypography.caption
                                            .copyWith(
                                              color: fg.danger,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  FinGrowButton(
                                    text: _onlineSignInMode
                                        ? 'Sign In'
                                        : 'Unlock',
                                    isLoading: _isLoading,
                                    onPressed: _handleUnlockOrSignIn,
                                  ),
                                  if (!_onlineSignInMode &&
                                      _biometricAvailable) ...[
                                    const SizedBox(height: 10),
                                    OutlinedButton.icon(
                                      onPressed: _isLoading
                                          ? null
                                          : _handleBiometricUnlock,
                                      icon: const Icon(
                                        Icons.fingerprint_rounded,
                                      ),
                                      label: const Text(
                                        'Unlock with Fingerprint',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : _showRecoveryDialog,
                              child: Text(
                                'Forgot password?',
                                style: FinGrowTypography.labelMedium.copyWith(
                                  color: fg.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),

                            if (_hasLocalVault)
                              TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : () => setState(() {
                                        _onlineSignInMode = !_onlineSignInMode;
                                        _needsTwoFactor = false;
                                        _errorMessage = null;
                                      }),
                                child: Text(
                                  _onlineSignInMode
                                      ? 'Unlock local vault instead'
                                      : 'Sign in online / switch account',
                                  style: FinGrowTypography.labelMedium.copyWith(
                                    color: fg.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => context.go('/vault-setup'),
                              child: Text(
                                'Create a new FinGrow account',
                                style: FinGrowTypography.labelMedium.copyWith(
                                  color: fg.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (!_checkingVault && !keyboardVisible)
              Padding(
                padding: const EdgeInsets.only(right: 20, bottom: 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'assets/brand/thrytes_logo.png',
                    width: 84,
                    height: 21,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRecoveryDialog() async {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    final codeCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    String? challengeId;
    var method = 'key';
    var busy = false;
    String? modalError;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setModalState) => AlertDialog(
          title: const Text('Recover Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailCtrl,
                  enabled: !busy && challengeId == null,
                  decoration: const InputDecoration(labelText: 'Account Email'),
                ),
                DropdownButton<String>(
                  value: method,
                  items: const [
                    DropdownMenuItem(
                      value: 'key',
                      child: Text('Recovery key (offline)'),
                    ),
                    DropdownMenuItem(value: 'email', child: Text('Email OTP')),
                    DropdownMenuItem(
                      value: 'totp',
                      child: Text('Google Authenticator'),
                    ),
                  ],
                  onChanged: busy
                      ? null
                      : (value) => setModalState(() {
                          method = value!;
                          challengeId = null;
                          codeCtrl.clear();
                          modalError = null;
                        }),
                ),
                if (method != 'email' || challengeId != null) ...[
                  TextField(
                    controller: codeCtrl,
                    obscureText: method == 'key',
                    decoration: InputDecoration(
                      labelText: method == 'key'
                          ? 'Recovery key'
                          : '6-digit code',
                    ),
                  ),
                  TextField(
                    controller: newPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'New master password',
                    ),
                  ),
                ],
                if (modalError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    modalError!,
                    style: TextStyle(color: FinGrowPalette.of(context).danger),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      setModalState(() {
                        busy = true;
                        modalError = null;
                      });
                      try {
                        if (method == 'email' && challengeId == null) {
                          final challenge =
                              await FinGrowBackendClient.requestRecoveryOtp(
                                emailCtrl.text,
                              );
                          if (!dialogCtx.mounted) return;
                          setModalState(() {
                            challengeId = challenge.challengeId;
                            busy = false;
                          });
                          return;
                        }
                        await VaultRecovery.reset(
                          emailCtrl.text.trim().toLowerCase(),
                          method,
                          codeCtrl.text.trim(),
                          challengeId ?? '',
                          newPassCtrl.text,
                        );
                        if (!dialogCtx.mounted) return;
                        newPassCtrl.clear();
                        codeCtrl.clear();
                        Navigator.pop(dialogCtx);
                      } catch (e) {
                        if (!dialogCtx.mounted) return;
                        setModalState(() {
                          busy = false;
                          modalError = e is StateError ? e.message : '$e';
                        });
                      }
                    },
              child: Text(
                method == 'email' && challengeId == null
                    ? 'Send Recovery OTP'
                    : 'Verify & Reset',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
