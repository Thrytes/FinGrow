import '../../core/money/currencies.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/vault_auth_service.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';

enum _SetupStep { form, otp, consent }

class VaultSetupScreen extends ConsumerStatefulWidget {
  const VaultSetupScreen({super.key});

  @override
  ConsumerState<VaultSetupScreen> createState() => _VaultSetupScreenState();
}

class _VaultSetupScreenState extends ConsumerState<VaultSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();


  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  _SetupStep _step = _SetupStep.form;
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String _selectedCurrency = 'INR';
  String? _otpChallengeId;
  String? _errorMessage;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;
  FinGrowRemoteSession? _verifiedRemoteSession;


  bool _consentCloudSync = true;
  bool _consentLocalVault = true;
  bool _consentSms = true;
  bool _consentAi = true;
  bool _agreedTerms = true;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldown([int seconds = 45]) {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldown = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown -= 1);
      }
    });
  }

  String get _otpCode => _otpControllers.map((c) => c.text.trim()).join();

  void _clearOtp() {
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  Future<void> _handleRequestOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final challenge = await FinGrowBackendClient.requestAccountOtp(
        email: _emailController.text.trim().toLowerCase(),
        fullName: _nameController.text.trim(),
        currency: _selectedCurrency,
      );
      if (!mounted) return;
      _clearOtp();
      setState(() {
        _otpChallengeId = challenge.challengeId;
        _step = _SetupStep.otp;
      });
      _startCooldown(45);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _otpFocusNodes.first.requestFocus();
      });
    } catch (error) {
      if (!mounted) return;
      final msg = error is StateError ? error.message : error.toString();
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResendOtp() async {
    if (_resendCooldown > 0 || _isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final challenge = await FinGrowBackendClient.requestAccountOtp(
        email: _emailController.text.trim().toLowerCase(),
        fullName: _nameController.text.trim(),
        currency: _selectedCurrency,
      );
      if (!mounted) return;
      _clearOtp();
      setState(() => _otpChallengeId = challenge.challengeId);
      _startCooldown(60);
      _otpFocusNodes.first.requestFocus();
    } catch (error) {
      if (!mounted) return;
      final msg = error is StateError ? error.message : error.toString();
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    final code = _otpCode;
    if (code.length != 6 || _otpChallengeId == null || _isLoading) {
      setState(() => _errorMessage = 'Enter the complete 6-digit code.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final session = await FinGrowBackendClient.verifyAccountOtp(
        challengeId: _otpChallengeId!,
        email: _emailController.text.trim().toLowerCase(),
        fullName: _nameController.text.trim(),
        password: _passwordController.text,
        code: code,
      );
      if (!mounted) return;
      setState(() {
        _verifiedRemoteSession = session;
        _step = _SetupStep.consent;
      });
    } catch (error) {
      if (!mounted) return;
      final msg = error is StateError ? error.message : error.toString();
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCompleteSetup() async {
    final remoteSession = _verifiedRemoteSession;
    if (remoteSession == null) return;
    if (!_agreedTerms || !_consentCloudSync || !_consentLocalVault) {
      setState(
        () => _errorMessage =
            'Accept the Terms & essential local vault/cloud sync consents to continue.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await VaultAuthService.completeRegistration(
        remoteSession: remoteSession,
        masterPassword: _passwordController.text,
        currency: _selectedCurrency,
        consents: FinGrowConsentChoices(
          transactionalSms: _consentSms,
          encryptedCloudSync: _consentCloudSync,
          localVault: _consentLocalVault,
          thirdPartyAI: _consentAi,
        ),
        sessionNotifier: ref.read(vaultSessionProvider.notifier),
      );


      if (mounted) context.go('/home');
    } catch (error) {
      if (!mounted) return;
      final msg = error is StateError ? error.message : error.toString();
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);

    return Scaffold(
      backgroundColor: fg.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          switch (_step) {
            _SetupStep.form => 'Create Account',
            _SetupStep.otp => 'Verify Email',
            _SetupStep.consent => 'Privacy & Consents',
          },
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _isLoading
              ? null
              : () {
                  if (_step == _SetupStep.otp) {
                    setState(() {
                      _step = _SetupStep.form;
                      _errorMessage = null;
                    });
                  } else if (_step == _SetupStep.consent) {
                    setState(() {
                      _step = _SetupStep.otp;
                      _errorMessage = null;
                    });
                  } else {
                    context.go('/onboarding');
                  }
                },
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: switch (_step) {
            _SetupStep.form => _buildFormStep(fg),
            _SetupStep.otp => _buildOtpStep(fg),
            _SetupStep.consent => _buildConsentStep(fg),
          },
        ),
      ),
    );
  }

  Widget _buildFormStep(FinGrowPalette fg) {
    return SingleChildScrollView(
      key: const ValueKey('setup-form'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set Up Your Workspace',
              style: FinGrowTypography.displayLarge.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 6),
            Text(
              'Verify your email online to sync across devices, while your master password stays encrypted locally.',
              style: FinGrowTypography.bodyMedium.copyWith(
                color: fg.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            FinGrowCard(
              child: Column(
                children: [
                  FinGrowTextField(
                    controller: _nameController,
                    label: 'FULL NAME',
                    hintText: 'Your name',
                    prefixIcon: Icon(
                      Icons.person_outline_rounded,
                      color: fg.textSecondary,
                    ),
                    validator: (val) => (val == null || val.trim().length < 2)
                        ? 'Enter your full name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FinGrowTextField(
                    controller: _emailController,
                    label: 'EMAIL ADDRESS',
                    hintText: 'We will send a 6-digit verification code',
                    prefixIcon: Icon(
                      Icons.mail_outline_rounded,
                      color: fg.textSecondary,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) =>
                        (val == null ||
                            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(val.trim()))
                        ? 'Enter a valid email address'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PRIMARY CURRENCY',
                        style: FinGrowTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: fg.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCurrency,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: fg.surfaceAlt,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        items: currencyMenuItems,
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedCurrency = val);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FinGrowTextField(
                    controller: _passwordController,
                    label: 'MASTER PASSWORD',
                    hintText: '8 to 128 characters',
                    obscureText: !_isPasswordVisible,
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
                        () => _isPasswordVisible = !_isPasswordVisible,
                      ),
                    ),
                    validator: (val) =>
                        (val == null || val.length < 8 || val.length > 128)
                        ? 'Use 8 to 128 characters'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FinGrowTextField(
                    controller: _confirmPasswordController,
                    label: 'CONFIRM MASTER PASSWORD',
                    hintText: 'Re-enter master password',
                    obscureText: !_isPasswordVisible,
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      color: fg.textSecondary,
                    ),
                    validator: (val) {
                      if (val != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              _ErrorBanner(message: _errorMessage!, fg: fg),
            ],
            const SizedBox(height: 24),
            FinGrowButton(
              text: 'Continue & Send Verification Code',
              isLoading: _isLoading,
              onPressed: _handleRequestOtp,
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: _isLoading ? null : () => context.go('/unlock'),
                child: Text(
                  'Already have an account? Sign in',
                  style: FinGrowTypography.labelMedium.copyWith(
                    color: fg.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpStep(FinGrowPalette fg) {
    final email = _emailController.text.trim().toLowerCase();
    return SingleChildScrollView(
      key: const ValueKey('setup-otp'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: fg.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.mark_email_read_outlined, color: fg.primary, size: 28),
          ),
          const SizedBox(height: 18),
          Text(
            'Enter the code',
            style: FinGrowTypography.displayLarge.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          Text(
            'Sent a 6-digit verification code to\n$email\n(Check your spam or junk folder if it doesn\'t arrive.)',
            textAlign: TextAlign.center,
            style: FinGrowTypography.bodyMedium.copyWith(color: fg.textSecondary),
          ),
          const SizedBox(height: 28),
          FinGrowCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 44,
                  height: 54,
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _otpFocusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    style: FinGrowTypography.headingLarge.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: fg.surfaceAlt,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: fg.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: fg.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: fg.primary, width: 2),
                      ),
                    ),
                    onChanged: (value) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                      if (value.length > 1) {

                        final digits = value.replaceAll(RegExp(r'\D'), '');
                        for (var i = 0; i < 6; i++) {
                          _otpControllers[i].text =
                              i < digits.length ? digits[i] : '';
                        }
                        if (digits.length >= 6) {
                          _otpFocusNodes[5].unfocus();
                          _handleVerifyOtp();
                        } else if (digits.isNotEmpty) {
                          _otpFocusNodes[digits.length.clamp(0, 5)]
                              .requestFocus();
                        }
                        return;
                      }
                      if (value.isNotEmpty && index < 5) {
                        _otpFocusNodes[index + 1].requestFocus();
                      } else if (value.isEmpty && index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                      }
                      if (_otpCode.length == 6) {
                        _handleVerifyOtp();
                      }
                    },
                  ),
                );
              }),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            _ErrorBanner(message: _errorMessage!, fg: fg),
          ],
          const SizedBox(height: 24),
          FinGrowButton(
            text: 'Verify Code',
            isLoading: _isLoading,
            onPressed: _handleVerifyOtp,
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: (_resendCooldown > 0 || _isLoading)
                ? null
                : _handleResendOtp,
            child: Text(
              _resendCooldown > 0
                  ? 'Resend code in 0:${_resendCooldown.toString().padLeft(2, '0')}'
                  : 'Didn\'t receive the code? Resend',
              style: FinGrowTypography.labelMedium.copyWith(
                color: _resendCooldown > 0 ? fg.textMuted : fg.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentStep(FinGrowPalette fg) {
    return SingleChildScrollView(
      key: const ValueKey('setup-consent'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Terms & Privacy Consents',
            style: FinGrowTypography.displayLarge.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            'In line with DPDP Act 2023 & GDPR: documents are cached locally for 7 days once backed up and retained in your profile\'s backend storage for 30 days. Encrypted snapshots sync every 1 minute when online, and you can export or permanently delete your account anytime.',
            style: FinGrowTypography.bodySmall.copyWith(color: fg.textSecondary),
          ),
          const SizedBox(height: 16),
          FinGrowCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _consentLocalVault,
                  onChanged: (v) => setState(() => _consentLocalVault = v),
                  title: Text(
                    'Encrypted Local Vault (Required)',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Stores your ledger & receipts locally using AES-256-GCM.',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                ),
                const Divider(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _consentCloudSync,
                  onChanged: (v) => setState(() => _consentCloudSync = v),
                  title: Text(
                    'Zero-Knowledge Cloud Sync (Required)',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Syncs encrypted snapshots between Desktop & Mobile. Your master password is never sent.',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                ),
                const Divider(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _consentSms,
                  onChanged: (v) => setState(() => _consentSms = v),
                  title: Text(
                    'On-Device Transaction Notifications',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Parses bank/UPI alerts locally on this device only. OTPs and personal messages are ignored.',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                ),
                const Divider(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _consentAi,
                  onChanged: (v) => setState(() => _consentAi = v),
                  title: Text(
                    'Self-Hosted AI Document & Insights (Qwen 3VL)',
                    style: FinGrowTypography.headingSmall,
                  ),
                  subtitle: Text(
                    'Enabled by default. Uses FinGrow\'s self-hosted Qwen 3VL model to extract receipt fields or answer financial questions when requested.',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _agreedTerms,
            onChanged: (v) => setState(() => _agreedTerms = v ?? false),
            title: Text(
              'I agree to the FinGrow Terms of Service and Privacy Charter.',
              style: FinGrowTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            _ErrorBanner(message: _errorMessage!, fg: fg),
          ],
          const SizedBox(height: 18),
          FinGrowButton(
            text: 'Accept & Open Workspace',
            isLoading: _isLoading,
            onPressed: _handleCompleteSetup,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.fg});

  final String message;
  final FinGrowPalette fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fg.dangerLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.dangerBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: fg.danger, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: FinGrowTypography.bodySmall.copyWith(
                color: fg.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
