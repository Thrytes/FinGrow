import 'dart:async';
import 'vault_recovery.dart';
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../database/database.dart';
import '../encryption/vault_credential_service.dart';
import '../state/vault_state.dart';
import 'backend_client.dart';
import 'backend_sync_credentials.dart';
import 'vault_sync_service.dart';

class FinGrowConsentChoices {
  const FinGrowConsentChoices({
    this.transactionalSms = true,
    this.encryptedCloudSync = true,
    this.localVault = true,
    this.thirdPartyAI = true,
  });

  final bool transactionalSms;
  final bool encryptedCloudSync;
  final bool localVault;
  final bool thirdPartyAI;
}

abstract final class VaultAuthService {
  static String _consentKey(String email) =>
      'fingrow_consents_accepted:${email.trim().toLowerCase()}';

  static Future<bool> hasLocalConsent(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_consentKey(email));
      if (raw == null) return false;
      final parsed = jsonDecode(raw) as Map<String, dynamic>;
      final consents = parsed['consents'] as Map<String, dynamic>?;
      return consents?['encryptedCloudSync'] == true &&
          consents?['localVault'] == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> saveLocalConsent(
    String email,
    FinGrowConsentChoices choices,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _consentKey(email),
        jsonEncode({
          'email': email.trim().toLowerCase(),
          'version': '2026.11-v1',
          'consents': {
            'transactionalSms': choices.transactionalSms,
            'encryptedCloudSync': choices.encryptedCloudSync,
            'localVault': choices.localVault,
            'thirdPartyAI': choices.thirdPartyAI,
          },
          'consentedAt': DateTime.now().toIso8601String(),
        }),
      );
    } catch (_) {

    }
  }

  static Future<bool> isThirdPartyAiEnabled(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_consentKey(email));
      if (raw == null) return false;
      final parsed = jsonDecode(raw) as Map<String, dynamic>;
      final consents = parsed['consents'] as Map<String, dynamic>?;
      return consents?['thirdPartyAI'] == true;
    } catch (_) {
      return false;
    }
  }


  static Future<void> completeRegistration({
    required FinGrowRemoteSession remoteSession,
    required String masterPassword,
    required String currency,
    required FinGrowConsentChoices consents,
    required VaultSessionNotifier sessionNotifier,
  }) async {
    await FinGrowBackendClient.saveConsent(
      token: remoteSession.accessToken,
      transactionalSms: consents.transactionalSms,
      encryptedCloudSync: consents.encryptedCloudSync,
      localVault: consents.localVault,
      thirdPartyAI: consents.thirdPartyAI,
    );
    await saveLocalConsent(remoteSession.email, consents);

    final activeProfile = remoteSession.profiles.firstWhere(
      (p) => p.id == remoteSession.activeProfileId,
      orElse: () => remoteSession.profiles.first,
    );

    final existingIdentity = await VaultCredentialService.identity();
    if (existingIdentity != null) {
      await VaultCredentialService.delete();
      await AppDatabase.deleteLocalDatabaseFiles();
    }

    var createdLocalMaterial = false;
    try {
      final material = await VaultCredentialService.create(
        masterPassword: masterPassword,
        email: remoteSession.email,
        userName: remoteSession.fullName,
      );
      createdLocalMaterial = true;

      final db = AppDatabase.encrypted(databaseKey: material.databaseKey);
      try {
        await _seedInitialDatabase(
          db: db,
          userId: remoteSession.userId,
          email: remoteSession.email,
          fullName: remoteSession.fullName,
          profiles: remoteSession.profiles,
          activeProfileId: activeProfile.id,
          currency: currency,
        );
      } finally {
        await db.close();
      }

      final syncKey = await FinGrowBackendClient.deriveSyncKey(
        masterPassword,
        activeProfile.syncSalt,
      );
      await BackendSyncCredentials.save(
        accessToken: remoteSession.accessToken,
        userId: remoteSession.userId,
        email: remoteSession.email,
        profileId: activeProfile.id,
        syncSalt: activeProfile.syncSalt,
        syncKey: syncKey,
        profiles: _toMeta(remoteSession.profiles),
        consented: true,
      );

      unawaited(VaultRecovery.enroll(remoteSession.email.toLowerCase(), masterPassword,
          remoteSession.accessToken).catchError((_) {}));

      sessionNotifier.unlock(
        userId: remoteSession.userId,
        profileId: activeProfile.id,
        databaseKey: material.databaseKey,
        userName: remoteSession.fullName,
        profileName: activeProfile.name,
      );


      final syncDb = AppDatabase.encrypted(databaseKey: material.databaseKey);
      try {
        await VaultSyncService.synchronize(
          database: syncDb,
          databaseKey: material.databaseKey,
        );
      } catch (_) {

      } finally {
        await syncDb.close();
      }
    } catch (error) {
      if (createdLocalMaterial) {
        await VaultCredentialService.delete();
      }
      sessionNotifier.lock();
      rethrow;
    }
  }


  static Future<FinGrowLoginResult> signInOnline({
    required String email,
    required String password,
    String? twoFactorCode,
    String? twoFactorChallengeId,
    required VaultSessionNotifier sessionNotifier,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final result = await FinGrowBackendClient.signInWithPassword(
      email: cleanEmail,
      password: password,
      twoFactorCode: twoFactorCode,
      twoFactorChallengeId: twoFactorChallengeId,
    );
    if (result.twoFactorRequired || result.session == null) {
      return result;
    }

    final remoteSession = result.session!;
    final activeProfile = remoteSession.profiles.firstWhere(
      (p) => p.id == remoteSession.activeProfileId,
      orElse: () => remoteSession.profiles.first,
    );


    final existingIdentity = await VaultCredentialService.identity();
    VaultUnlockMaterial? material;
    if (existingIdentity != null &&
        existingIdentity.email.toLowerCase() == cleanEmail) {
      material = await VaultCredentialService.verify(password);
    }

    if (material == null) {


      if (existingIdentity != null) {
        throw StateError('An encrypted vault is already on this device. Unlock or recover it before signing in.');
      }
      material = await VaultCredentialService.create(
        masterPassword: password,
        email: remoteSession.email,
        userName: remoteSession.fullName,
      );
      final db = AppDatabase.encrypted(databaseKey: material.databaseKey);
      try {
        await _seedInitialDatabase(
          db: db,
          userId: remoteSession.userId,
          email: remoteSession.email,
          fullName: remoteSession.fullName,
          profiles: remoteSession.profiles,
          activeProfileId: activeProfile.id,
          currency: activeProfile.currency,
        );
      } finally {
        await db.close();
      }
    }

    await VaultRecovery.store.write(key: VaultRecovery.slot(cleanEmail, 'sync'), value: remoteSession.syncSecretWrap);
    unawaited(VaultRecovery.enroll(cleanEmail, password, remoteSession.accessToken).catchError((_) {}));
    final syncKey = await FinGrowBackendClient.deriveSyncKey(
      await VaultRecovery.syncSecret(cleanEmail, password),
      activeProfile.syncSalt,
    );
    await BackendSyncCredentials.save(
      accessToken: remoteSession.accessToken,
      userId: remoteSession.userId,
      email: remoteSession.email,
      profileId: activeProfile.id,
      syncSalt: activeProfile.syncSalt,
      syncKey: syncKey,
      profiles: _toMeta(remoteSession.profiles),
      consented: remoteSession.consented,
    );

    if (remoteSession.consented) {
      await saveLocalConsent(remoteSession.email, const FinGrowConsentChoices());
    }

    final db = AppDatabase.encrypted(databaseKey: material.databaseKey);
    try {
      final profiles = await db.select(db.profiles).get();
      final resolvedProfile = profiles.firstWhere(
        (p) => p.id == activeProfile.id,
        orElse: () => profiles.first,
      );
      final preferences = await (db.select(
        db.preferencesTable,
      )..where((row) => row.activeProfileId.equals(resolvedProfile.id)))
          .getSingleOrNull();
      final savedAutoLock =
          int.tryParse(preferences?.autoLockMinutes ?? '') ?? 3;
      final autoLockMinutes =
          [1, 3, 5, 10, 30].contains(savedAutoLock) ? savedAutoLock : 3;

      sessionNotifier.unlock(
        userId: remoteSession.userId,
        profileId: resolvedProfile.id,
        databaseKey: material.databaseKey,
        userName: remoteSession.fullName,
        profileName: resolvedProfile.name,
        autoLockMinutes: autoLockMinutes,
        isPrivacyMaskActive: preferences?.privacyMode,
      );
    } finally {
      await db.close();
    }

    return result;
  }


  static Future<bool> unlockLocalVault({
    required String password,
    required VaultSessionNotifier sessionNotifier,
  }) async {
    final material = await VaultCredentialService.verify(password);
    if (material == null) return false;

    final db = AppDatabase.encrypted(databaseKey: material.databaseKey);
    User? user;
    Profile? profile;
    PreferencesTableData? preferences;
    try {
      final users = await db.select(db.users).get();
      final profiles = await db.select(db.profiles).get();
      user = users.isEmpty ? null : users.first;
      profile = profiles.isEmpty ? null : profiles.first;
      preferences = profile == null
          ? null
          : await (db.select(db.preferencesTable)
                  ..where((row) => row.activeProfileId.equals(profile!.id)))
                .getSingleOrNull();
    } finally {
      await db.close();
    }

    if (user == null || profile == null) {
      throw StateError(
        'Vault profile is missing. Sign in online or restore a backup to continue.',
      );
    }

    final savedAutoLock =
        int.tryParse(preferences?.autoLockMinutes ?? '') ?? 3;
    final autoLockMinutes =
        [1, 3, 5, 10, 30].contains(savedAutoLock) ? savedAutoLock : 3;

    sessionNotifier.unlock(
      userId: user.id,
      profileId: profile.id,
      databaseKey: material.databaseKey,
      userName: user.fullName,
      profileName: profile.name,
      autoLockMinutes: autoLockMinutes,
      isPrivacyMaskActive: preferences?.privacyMode,
    );

    final email = user.email.toLowerCase();
    final selectedProfile = profile;
    final generation = sessionNotifier.unlockGeneration;
    bool stillUnlocked() => sessionNotifier.isUnlocked && sessionNotifier.unlockGeneration == generation;
    unawaited(() async {
      var pending = false;
      for (var attempt = 0; (attempt < 12 || pending) && stillUnlocked(); attempt++) {
        try {
          pending = await VaultRecovery.store.containsKey(key: VaultRecovery.slot(email, 'pending'));
          if (pending) {
            await VaultRecovery.resume(email, password);
            await BackendSyncCredentials.clear();
          }
          final existing = await BackendSyncCredentials.read();
          if (existing != null) {
            if (!(await VaultRecovery.store.containsKey(key: VaultRecovery.slot(email, 'device')))) {
              await VaultRecovery.enroll(email, password, existing.accessToken);
            }
            return;
          }
          final login = await FinGrowBackendClient.signInWithPassword(email: email, password: password);
          final session = login.session;
          if (session == null || !stillUnlocked()) return;
          final active = session.profiles.firstWhere((p) => p.id == selectedProfile.id, orElse: () => session.profiles.first);
          final key = await FinGrowBackendClient.deriveSyncKey(await VaultRecovery.syncSecret(email, password), active.syncSalt);
          if (!stillUnlocked()) return;
          await BackendSyncCredentials.save(accessToken: session.accessToken, userId: session.userId,
            email: session.email, profileId: active.id, syncSalt: active.syncSalt, syncKey: key,
            profiles: _toMeta(session.profiles), consented: session.consented);
          return;
        } catch (_) {
          await Future<void>.delayed(Duration(seconds: attempt < 12 ? 12 : 60));
        }
      }
    }());

    return true;
  }


  static Future<bool> unlockWithBiometricKey({
    required String databaseKey,
    required String expectedProfileId,
    required VaultSessionNotifier sessionNotifier,
  }) async {
    final db = AppDatabase.encrypted(databaseKey: databaseKey);
    try {
      final users = await db.select(db.users).get();
      final profiles = await db.select(db.profiles).get();
      if (users.isEmpty || profiles.isEmpty) return false;
      final user = users.first;
      final profile = profiles.firstWhere(
        (p) => p.id == expectedProfileId,
        orElse: () => profiles.first,
      );
      if (profile.id != expectedProfileId) return false;
      final preferences = await (db.select(
        db.preferencesTable,
      )..where((row) => row.activeProfileId.equals(profile.id)))
          .getSingleOrNull();
      final savedAutoLock =
          int.tryParse(preferences?.autoLockMinutes ?? '') ?? 3;
      final autoLockMinutes =
          [1, 3, 5, 10, 30].contains(savedAutoLock) ? savedAutoLock : 3;

      sessionNotifier.unlock(
        userId: user.id,
        profileId: profile.id,
        databaseKey: databaseKey,
        userName: user.fullName,
        profileName: profile.name,
        autoLockMinutes: autoLockMinutes,
        isPrivacyMaskActive: preferences?.privacyMode,
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      await db.close();
    }
  }


  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    String? twoFactorCode,
    String? twoFactorChallengeId,
    required VaultSessionNotifier sessionNotifier,
  }) async {
    if (newPassword.length < 8) {
      throw ArgumentError('New password must be at least 8 characters.');
    }
    final oldMaterial = await VaultCredentialService.verify(currentPassword);
    if (oldMaterial == null) {
      throw StateError('Current master password is incorrect.');
    }

    final email = oldMaterial.email.toLowerCase();
    final creds = await BackendSyncCredentials.read();
    final secret = await VaultRecovery.syncSecret(email, currentPassword);
    final wrap = await VaultRecovery.seal(newPassword, email, 'credential', {'secret': secret});
    if (creds != null) {
      await FinGrowBackendClient.changePassword(token: creds.accessToken, currentPassword: currentPassword,
        newPassword: newPassword, syncSecretWrap: wrap, twoFactorCode: twoFactorCode,
        twoFactorChallengeId: twoFactorChallengeId);
    }
    await VaultCredentialService.create(masterPassword: newPassword, email: email,
      userName: oldMaterial.userName, databaseKey: oldMaterial.databaseKey);
    await VaultRecovery.store.write(key: VaultRecovery.slot(email, 'sync'), value: wrap);
    await VaultRecovery.store.delete(key: VaultRecovery.slot(email, 'key'));
    await VaultRecovery.store.delete(key: VaultRecovery.slot(email, 'device'));
    if (creds != null) unawaited(VaultRecovery.enroll(email, newPassword, creds.accessToken).catchError((_) {}));
    sessionNotifier.lock();
    await unlockLocalVault(password: newPassword, sessionNotifier: sessionNotifier);
  }


  static Future<void> signOut({
    required VaultSessionNotifier sessionNotifier,
    bool wipeLocalVault = false,
  }) async {
    final creds = await BackendSyncCredentials.read();
    if (creds != null) {
      await FinGrowBackendClient.logout(creds.accessToken);
      await BackendSyncCredentials.clear();
    }
    if (wipeLocalVault) {
      await VaultCredentialService.delete();
      await AppDatabase.deleteLocalDatabaseFiles();
    }
    sessionNotifier.lock();
  }

  static Future<void> _seedInitialDatabase({
    required AppDatabase db,
    required String userId,
    required String email,
    required String fullName,
    required List<FinGrowRemoteProfile> profiles,
    required String activeProfileId,
    required String currency,
  }) async {
    await db.transaction(() async {
      await db
          .into(db.users)
          .insert(
            UsersCompanion.insert(
              id: userId,
              email: email,
              fullName: fullName,
            ),
          );
      for (final p in profiles) {
        await db
            .into(db.profiles)
            .insert(
              ProfilesCompanion.insert(
                id: p.id,
                userId: userId,
                name: p.name,
                kind: p.kind,
              ),
            );
      }
      await db
          .into(db.accounts)
          .insert(
            AccountsCompanion.insert(
              id: const Uuid().v4(),
              profileId: activeProfileId,
              name: 'Cash Wallet',
              institution: 'Cash',
              type: 'cash',
              currency: drift.Value(currency),
              balanceMinor: const drift.Value(0),
            ),
          );
      await db
          .into(db.preferencesTable)
          .insert(
            PreferencesTableCompanion.insert(
              id: const Uuid().v4(),
              activeProfileId: activeProfileId,
              currency: drift.Value(currency),
            ),
          );
    });
  }

  static List<BackendSyncProfileMeta> _toMeta(
    List<FinGrowRemoteProfile> profiles,
  ) =>
      profiles
          .map(
            (p) => BackendSyncProfileMeta(
              id: p.id,
              name: p.name,
              kind: p.kind,
              currency: p.currency,
              syncSalt: p.syncSalt,
            ),
          )
          .toList();
}
