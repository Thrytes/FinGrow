import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'vault_cipher.dart';

class VaultUnlockMaterial {
  const VaultUnlockMaterial({
    required this.databaseKey,
    required this.email,
    required this.userName,
  });

  final String databaseKey;
  final String email;
  final String userName;
}

class VaultIdentity {
  const VaultIdentity({required this.email, required this.userName});

  final String email;
  final String userName;
}


abstract final class VaultCredentialService {
  static const _storageKey = 'fingrow.local-vault.credential.v1';
  static const _credentialMarker = 'FinGrow local vault credential v1';
  static const _storage = FlutterSecureStorage();
  static const _iterations = VaultCipher.defaultIterations;

  static Future<bool> hasVault() async {
    return await _storage.read(key: _storageKey) != null;
  }

  static Future<VaultIdentity?> identity() async {
    final stored = await _storage.read(key: _storageKey);
    if (stored == null) return null;
    try {
      final data = jsonDecode(stored) as Map<String, dynamic>;
      if (data['version'] != 1) return null;
      return VaultIdentity(
        email: data['email'] as String? ?? '',
        userName: data['userName'] as String? ?? 'User',
      );
    } catch (_) {
      return null;
    }
  }

  static Future<VaultUnlockMaterial> create({
    required String masterPassword,
    required String email,
    required String userName,
    String? databaseKey,
  }) async {
    final cipher = VaultCipher(iterations: _iterations);
    final salt = cipher.generateSalt();
    final secretKey = await cipher.deriveKey(masterPassword, salt);
    final check = await cipher.encrypt(
      plaintext: databaseKey == null ? _credentialMarker : '$_credentialMarker:$databaseKey',
      key: secretKey,
      salt: salt,
      email: email,
    );

    final credential = jsonEncode({
      'version': 1,
      'email': email,
      'userName': userName,
      'payload': check.toJson(email: email),
    });
    await _storage.write(key: _storageKey, value: credential);

    return VaultUnlockMaterial(
      databaseKey: databaseKey ?? _toHex(await secretKey.extractBytes()),
      email: email,
      userName: userName,
    );
  }

  static Future<VaultUnlockMaterial?> verify(String masterPassword) async {
    final stored = await _storage.read(key: _storageKey);
    if (stored == null) return null;

    try {
      final data = jsonDecode(stored) as Map<String, dynamic>;
      if (data['version'] != 1) return null;
      final email = data['email'] as String;
      final userName = data['userName'] as String? ?? 'User';
      final payloadJson = Map<String, dynamic>.from(
        data['payload'] as Map<String, dynamic>,
      );
      final payload = EncryptedPayload.fromJson(payloadJson);
      final cipher = VaultCipher(iterations: payload.iterations);
      final secretKey = await cipher.deriveKey(masterPassword, payload.salt);
      final marker = await cipher.decrypt(
        payload: payload,
        key: secretKey,
        email: email,
      );
      final parts = marker.split(':');
      if (!_constantTimeEquals(parts.first, _credentialMarker) || parts.length > 2) return null;
      if (parts.length == 2 && !RegExp(r'^[a-f0-9]{64}$').hasMatch(parts.last)) return null;

      return VaultUnlockMaterial(
        databaseKey: parts.length == 2 ? parts.last : _toHex(await secretKey.extractBytes()),
        email: email,
        userName: userName,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> delete() => _storage.delete(key: _storageKey);

  static String _toHex(List<int> bytes) =>
      bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

  static bool _constantTimeEquals(String left, String right) {
    final leftBytes = utf8.encode(left);
    final rightBytes = utf8.encode(right);
    if (leftBytes.length != rightBytes.length) return false;

    var difference = 0;
    for (var index = 0; index < leftBytes.length; index++) {
      difference |= leftBytes[index] ^ rightBytes[index];
    }
    return difference == 0;
  }
}
