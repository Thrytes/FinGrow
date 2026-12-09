import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../encryption/vault_cipher.dart';
import '../encryption/vault_credential_service.dart';
import 'backend_client.dart';
import 'backend_sync_credentials.dart';

abstract final class VaultRecovery {
  static const store = FlutterSecureStorage();
  static String slot(String email, String kind) =>
      'fingrow:recovery:v2:$email:$kind';

  static Future<String> seal(
    String password,
    String email,
    String purpose,
    Map<String, dynamic> data,
  ) async {
    final salt = base64Encode(VaultCipher().generateSalt());
    final key = await FinGrowBackendClient.deriveSyncKey(password, salt);
    final envelope = await FinGrowBackendClient.encryptEnvelope(
      payload: data,
      syncKeyHex: key,
      profileId: '$purpose:$email',
    );
    return jsonEncode({'salt': salt, 'envelope': envelope});
  }

  static Future<Map<String, dynamic>> open(
    String password,
    String email,
    String purpose,
    String wrapped,
  ) async {
    final data = jsonDecode(wrapped) as Map<String, dynamic>;
    final key = await FinGrowBackendClient.deriveSyncKey(
      password,
      data['salt'] as String,
    );
    return FinGrowBackendClient.decryptEnvelope(
      envelope: data['envelope'] as Map<String, dynamic>,
      syncKeyHex: key,
      profileId: '$purpose:$email',
    );
  }

  static Future<String> syncSecret(String email, String password) async {
    final wrap = await store.read(key: slot(email, 'sync'));
    return wrap == null
        ? password
        : (await open(password, email, 'credential', wrap))['secret'] as String;
  }

  static Future<void> enroll(
    String email,
    String password,
    String token, {
    String? recoveryKey,
  }) async {
    final data = await FinGrowBackendClient.recoveryRequest('enroll', email, {
      'password': password,
    }, token: token);
    await store.write(
      key: slot(email, 'sync'),
      value: data['syncSecretWrap'] as String?,
    );
    await store.write(
      key: slot(email, 'device'),
      value: await FinGrowBackendClient.wrapSecretWithRecoveryKey(
        secret: password,
        recoveryKey: data['deviceKey'] as String,
        email: email,
      ),
    );
    if (recoveryKey != null) {
      await store.write(
        key: slot(email, 'key'),
        value: await FinGrowBackendClient.wrapSecretWithRecoveryKey(
          secret: jsonEncode({'password': password, 'ticket': data['ticket']}),
          recoveryKey: recoveryKey,
          email: email,
        ),
      );
    }
  }

  static Future<void> finish(
    String email,
    String password,
    Map<String, dynamic> pending,
  ) async {
    final data = await FinGrowBackendClient.recoveryRequest('commit', email, {
      'newPassword': password,
      'operation': pending['operation'],
      'ticket': pending['ticket'],
      'syncSecretWrap': pending['syncSecretWrap'],
    });
    await store.write(
      key: slot(email, 'device'),
      value: await FinGrowBackendClient.wrapSecretWithRecoveryKey(
        secret: password,
        recoveryKey: data['deviceKey'] as String,
        email: email,
      ),
    );
    final key = pending['recoveryKey'] as String?;
    if (key != null) {
      await store.write(
        key: slot(email, 'key'),
        value: await FinGrowBackendClient.wrapSecretWithRecoveryKey(
          secret: jsonEncode({'password': password, 'ticket': data['ticket']}),
          recoveryKey: key,
          email: email,
        ),
      );
    } else {
      await store.delete(key: slot(email, 'key'));
    }
    await BackendSyncCredentials.clear();
    await store.delete(key: slot(email, 'pending'));
  }

  static Future<void> resume(String email, String password) async {
    final raw = await store.read(key: slot(email, 'pending'));
    if (raw != null) {
      final pending = await open(password, email, 'pending', raw);
      await store.write(
        key: slot(email, 'sync'),
        value: pending['syncSecretWrap'] as String,
      );
      await finish(email, password, pending);
    }
  }

  static Future<void> reset(
    String email,
    String method,
    String code,
    String challengeId,
    String password,
  ) async {
    if (password.length < 8 || password.length > 128) {
      throw StateError('Use 8 to 128 characters.');
    }
    final wrapped = await store.read(
      key: slot(email, method == 'key' ? 'key' : 'device'),
    );
    if (wrapped == null) {
      throw StateError(
        'Use a device enrolled for this recovery method. Enroll in Settings after signing in.',
      );
    }
    late String old;
    late String ticket;
    if (method == 'key') {
      final backup = jsonDecode(
        await FinGrowBackendClient.unwrapSecretWithRecoveryKey(
          wrappedJson: wrapped,
          recoveryKey: code,
          email: email,
        ),
      );
      old = backup['password'] as String;
      ticket = backup['ticket'] as String;
    } else {
      final result = await FinGrowBackendClient.recoveryRequest(
        'verify',
        email,
        {'method': method, 'challengeId': challengeId, 'code': code},
      );
      old = await FinGrowBackendClient.unwrapSecretWithRecoveryKey(
        wrappedJson: wrapped,
        recoveryKey: result['deviceKey'] as String,
        email: email,
      );
      ticket = result['ticket'] as String;
    }
    final local = await VaultCredentialService.verify(old);
    if (local == null || local.email.toLowerCase() != email) {
      throw StateError('This recovery setup is out of date.');
    }
    if (old == password) throw StateError('Choose a different password.');
    final wrap = await seal(password, email, 'credential', {
      'secret': await syncSecret(email, old),
    });
    final pending = {
      'ticket': ticket,
      'operation': const Uuid().v4(),
      'syncSecretWrap': wrap,
      if (method == 'key') 'recoveryKey': code,
    };
    await store.write(
      key: slot(email, 'pending'),
      value: await seal(password, email, 'pending', pending),
    );
    await VaultCredentialService.create(
      masterPassword: password,
      email: local.email,
      userName: local.userName,
      databaseKey: local.databaseKey,
    );
    await store.write(key: slot(email, 'sync'), value: wrap);


    try {
      await finish(email, password, pending);
    } catch (_) {

    }
  }
}
