import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


abstract final class BiometricKeystoreChannel {
  static const _channel = MethodChannel('com.fingrow.app/biometrics');
  static const _storage = FlutterSecureStorage();
  static String _blobKey(String profileId) =>
      'fingrow.bio.keystore.v2.$profileId';

  static Future<bool> isFingerprintAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isFingerprintAvailable') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isProfileEnrolled(String profileId) async {
    try {
      final raw = await _storage.read(key: _blobKey(profileId));
      return raw != null && raw.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> enrollProfile({
    required String profileId,
    required String databaseKeyHex,
  }) async {
    final available = await isFingerprintAvailable();
    if (!available) return false;
    final keyBytes = utf8.encode(databaseKeyHex);
    final res = await _channel.invokeMapMethod<String, dynamic>(
      'enrollProfileBiometric',
      {
        'profileId': profileId,
        'secretBase64': base64Encode(Uint8List.fromList(keyBytes)),
      },
    );
    final iv = res?['iv']?.toString();
    final ciphertext = res?['ciphertext']?.toString();
    if (iv == null || ciphertext == null) return false;
    await _storage.write(
      key: _blobKey(profileId),
      value: jsonEncode({'version': 2, 'iv': iv, 'ciphertext': ciphertext}),
    );
    return true;
  }


  static Future<String?> authenticateProfile(String profileId) async {
    try {
      final available = await isFingerprintAvailable();
      if (!available) return null;
      final raw = await _storage.read(key: _blobKey(profileId));
      if (raw == null || raw.isEmpty) return null;
      final parsed = jsonDecode(raw) as Map<String, dynamic>;
      if (parsed['version'] != 2) return null;
      final iv = parsed['iv']?.toString() ?? '';
      final ciphertext = parsed['ciphertext']?.toString() ?? '';
      if (iv.isEmpty || ciphertext.isEmpty) return null;

      final clearBase64 = await _channel.invokeMethod<String>(
        'authenticateProfileBiometric',
        {
          'profileId': profileId,
          'ivBase64': iv,
          'ciphertextBase64': ciphertext,
        },
      );
      if (clearBase64 == null || clearBase64.isEmpty) return null;
      final decoded = utf8.decode(base64Decode(clearBase64));
      if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(decoded)) return null;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearProfile(String profileId) async {
    try {
      await _storage.delete(key: _blobKey(profileId));
    } catch (_) {}
    try {
      await _channel.invokeMethod<void>('clearProfileBiometric', {
        'profileId': profileId,
      });
    } catch (_) {}
  }
}
