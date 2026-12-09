import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BackendSyncProfileMeta {
  const BackendSyncProfileMeta({
    required this.id,
    required this.name,
    required this.kind,
    required this.currency,
    required this.syncSalt,
  });

  final String id;
  final String name;
  final String kind;
  final String currency;
  final String syncSalt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind,
    'currency': currency,
    'syncSalt': syncSalt,
  };

  factory BackendSyncProfileMeta.fromJson(Map<String, dynamic> json) =>
      BackendSyncProfileMeta(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Personal',
        kind: json['kind'] as String? ?? 'personal',
        currency: json['currency'] as String? ?? 'INR',
        syncSalt: json['syncSalt'] as String,
      );
}

class BackendSyncCredentials {
  const BackendSyncCredentials({
    required this.accessToken,
    required this.userId,
    required this.email,
    required this.profileId,
    required this.syncSalt,
    required this.syncKey,
    required this.revision,
    this.baseline,
    this.profiles = const [],
    this.consented = false,
  });

  final String accessToken;
  final String userId;
  final String email;
  final String profileId;
  final String syncSalt;
  final String syncKey;
  final int revision;
  final Map<String, dynamic>? baseline;
  final List<BackendSyncProfileMeta> profiles;
  final bool consented;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'accessToken': accessToken,
    'userId': userId,
    'email': email,
    'profileId': profileId,
    'syncSalt': syncSalt,
    'syncKey': syncKey,
    'revision': revision,
    'baseline': baseline,
    'profiles': profiles.map((p) => p.toJson()).toList(),
    'consented': consented,
  };

  factory BackendSyncCredentials.fromJson(Map<String, dynamic> json) =>
      BackendSyncCredentials(
        accessToken: json['accessToken'] as String,
        userId: json['userId'] as String,
        email: json['email'] as String? ?? '',
        profileId: json['profileId'] as String,
        syncSalt: json['syncSalt'] as String,
        syncKey: json['syncKey'] as String,
        revision: json['revision'] as int? ?? 0,
        baseline: json['baseline'] == null
            ? null
            : Map<String, dynamic>.from(json['baseline'] as Map),
        profiles: json['profiles'] is List
            ? (json['profiles'] as List)
                  .whereType<Map>()
                  .map(
                    (p) => BackendSyncProfileMeta.fromJson(
                      Map<String, dynamic>.from(p),
                    ),
                  )
                  .toList()
            : const [],
        consented: json['consented'] as bool? ?? false,
      );

  BackendSyncCredentials copyWith({
    String? accessToken,
    String? email,
    String? profileId,
    String? syncSalt,
    String? syncKey,
    int? revision,
    Map<String, dynamic>? baseline,
    bool clearBaseline = false,
    List<BackendSyncProfileMeta>? profiles,
    bool? consented,
  }) => BackendSyncCredentials(
    accessToken: accessToken ?? this.accessToken,
    userId: userId,
    email: email ?? this.email,
    profileId: profileId ?? this.profileId,
    syncSalt: syncSalt ?? this.syncSalt,
    syncKey: syncKey ?? this.syncKey,
    revision: revision ?? this.revision,
    baseline: clearBaseline ? null : baseline ?? this.baseline,
    profiles: profiles ?? this.profiles,
    consented: consented ?? this.consented,
  );

  static const _key = 'fingrow.backend.sync.v1';
  static const _storage = FlutterSecureStorage();

  static Future<BackendSyncCredentials?> read() async {
    final value = await _storage.read(key: _key);
    if (value == null) return null;
    try {
      final json = jsonDecode(value) as Map<String, dynamic>;
      if (json['version'] != 1) return null;
      return BackendSyncCredentials.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save({
    required String accessToken,
    required String userId,
    String email = '',
    required String profileId,
    required String syncSalt,
    required String syncKey,
    List<BackendSyncProfileMeta> profiles = const [],
    bool consented = false,
  }) async {
    final value = BackendSyncCredentials(
      accessToken: accessToken,
      userId: userId,
      email: email,
      profileId: profileId,
      syncSalt: syncSalt,
      syncKey: syncKey,
      revision: 0,
      profiles: profiles,
      consented: consented,
    );
    await _storage.write(key: _key, value: jsonEncode(value.toJson()));
  }

  static Future<void> update(BackendSyncCredentials value) =>
      _storage.write(key: _key, value: jsonEncode(value.toJson()));

  static Future<void> clear() => _storage.delete(key: _key);
}
