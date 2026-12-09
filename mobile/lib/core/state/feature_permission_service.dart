import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/palette.dart';
import '../theme/typography.dart';

enum FinGrowFeature {
  camera(
    key: 'camera',
    title: 'Camera & Receipt Access',
    description:
        'FinGrow uses your camera or photo library to capture receipts and extract expense details.',
    icon: Icons.camera_alt_outlined,
  ),
  files(
    key: 'files',
    title: 'Files & Document Storage',
    description:
        'FinGrow accesses selected PDFs and images to encrypt them in your local vault and profile cloud storage.',
    icon: Icons.folder_open_rounded,
  ),
  sms(
    key: 'sms',
    title: 'Transactional SMS & Alerts',
    description:
        'FinGrow reads bank and UPI alerts on-device when you open the app to suggest expenses. OTPs and personal texts are ignored.',
    icon: Icons.sms_outlined,
  ),
  ai(
    key: 'ai',
    title: 'FinGrow AI Processing',
    description:
        'Allow FinGrow AI to analyze your receipt, statement, or financial summary to generate suggestions.',
    icon: Icons.auto_awesome_rounded,
  ),
  biometrics(
    key: 'biometrics',
    title: 'Biometric Vault Unlock',
    description:
        'Use your device fingerprint or face unlock to open your encrypted FinGrow vault.',
    icon: Icons.fingerprint_rounded,
  );

  const FinGrowFeature({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String key;
  final String title;
  final String description;
  final IconData icon;
}

enum _PermissionChoice { always, once, deny }

abstract final class FeaturePermissionService {
  static String _prefKey(FinGrowFeature feature) =>
      'fg_perm_always_${feature.key}';

  static Future<bool> isAlwaysAllowed(FinGrowFeature feature) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_prefKey(feature)) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> revoke(FinGrowFeature feature) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefKey(feature));
    } catch (_) {}
  }


  static Future<bool> ensureConsent(
    BuildContext context,
    FinGrowFeature feature,
  ) async {
    if (await isAlwaysAllowed(feature)) return true;
    if (!context.mounted) return false;

    final fg = FinGrowPalette.of(context);
    final choice = await showDialog<_PermissionChoice>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(feature.icon, color: fg.primary, size: 32),
        title: Text(feature.title, style: FinGrowTypography.headingMedium),
        content: Text(
          feature.description,
          style: FinGrowTypography.bodySmall.copyWith(color: fg.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _PermissionChoice.deny),
            child: Text(
              "Don't Allow",
              style: TextStyle(color: fg.danger),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _PermissionChoice.once),
            child: const Text('Only This Time'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _PermissionChoice.always),
            child: const Text('Allow Always'),
          ),
        ],
      ),
    );

    if (choice == _PermissionChoice.always) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_prefKey(feature), true);
      } catch (_) {}
      return true;
    }
    return choice == _PermissionChoice.once;
  }
}
