import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../encryption/vault_cipher.dart';

class FinGrowRemoteProfile {
  const FinGrowRemoteProfile({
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

  factory FinGrowRemoteProfile.fromJson(Map<String, dynamic> json) =>
      FinGrowRemoteProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        kind: json['kind'] as String? ?? 'personal',
        currency: json['currency'] as String? ?? 'INR',
        syncSalt: json['syncSalt'] as String,
      );
}

class FinGrowRemoteSession {
  const FinGrowRemoteSession({
    this.syncSecretWrap,
    required this.accessToken,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.consented,
    required this.profiles,
    required this.activeProfileId,
  });

  final String? syncSecretWrap;
  final String accessToken;
  final String userId;
  final String email;
  final String fullName;
  final bool consented;
  final List<FinGrowRemoteProfile> profiles;
  final String activeProfileId;

  factory FinGrowRemoteSession.fromJson(Map<String, dynamic> json) {
    final user = Map<String, dynamic>.from(json['user'] as Map);
    final profiles = (json['profiles'] as List? ?? const [])
        .map(
          (item) => FinGrowRemoteProfile.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
    return FinGrowRemoteSession(
      syncSecretWrap: json['syncSecretWrap'] as String?,
      accessToken: json['accessToken'] as String,
      userId: user['id'] as String,
      email: user['email'] as String,
      fullName: user['fullName'] as String? ?? 'FinGrow user',
      consented: user['consented'] as bool? ?? false,
      profiles: profiles,
      activeProfileId:
          json['activeProfileId'] as String? ??
          (profiles.isNotEmpty ? profiles.first.id : ''),
    );
  }
}

class FinGrowLoginResult {
  final String? twoFactorChallengeId;
  final String? recoveryWrappedKey;

  const FinGrowLoginResult({
    this.session,
    this.twoFactorRequired = false,
    this.emailOtpEnabled = false,
    this.totpEnabled = false,
    this.twoFactorChallengeId,
    this.recoveryWrappedKey,
    this.error,
  });

  final FinGrowRemoteSession? session;
  final bool twoFactorRequired;
  final bool emailOtpEnabled;
  final bool totpEnabled;
  final String? error;
}

class FinGrowOtpChallenge {
  const FinGrowOtpChallenge(this.challengeId, this.expiresInSeconds);
  final String challengeId;
  final int expiresInSeconds;
}

class FinGrowBackendHealth {
  const FinGrowBackendHealth({
    required this.ok,
    required this.url,
    this.service,
    this.storage,
    this.smtpConfigured = false,
    this.error,
  });

  final bool ok;
  final String url;
  final String? service;
  final String? storage;
  final bool smtpConfigured;
  final String? error;
}

class FinGrowReceiptExtraction {
  const FinGrowReceiptExtraction({
    this.merchant,
    this.amountMinor,
    this.currency,
    this.occurredAt,
    this.category,
  });

  final String? merchant;
  final int? amountMinor;
  final String? currency;
  final String? occurredAt;
  final String? category;

  factory FinGrowReceiptExtraction.fromJson(Map<String, dynamic> json) =>
      FinGrowReceiptExtraction(
        merchant: json['merchant'] as String?,
        amountMinor: (json['amountMinor'] as num?)?.round(),
        currency: json['currency'] as String?,
        occurredAt: json['occurredAt'] as String?,
        category: json['category'] as String?,
      );
}

class FinGrowAiInsight {
  const FinGrowAiInsight({
    required this.title,
    required this.summary,
    required this.tone,
  });

  final String title;
  final String summary;
  final String tone;

  factory FinGrowAiInsight.fromJson(Map<String, dynamic> json) =>
      FinGrowAiInsight(
        title: json['title'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        tone: json['tone'] as String? ?? 'neutral',
      );
}

class FinGrowBackendClient {
  FinGrowBackendClient._();

  static const defaultProductionUrl = 'https://fingrow-backend-thrytes.vercel.app';

  static String _configuredBaseUrl() {
    const value = String.fromEnvironment(
      'FINGROW_BACKEND_URL',
      defaultValue: defaultProductionUrl,
    );
    return _validateBaseUrl(value);
  }

  static String _validateBaseUrl(String raw) {
    final uri = Uri.parse(raw.trim());
    final localDevelopmentHost = const {
      '10.0.2.2',
      'localhost',
      '127.0.0.1',
      '::1',
    }.contains(uri.host);
    if (uri.scheme != 'https' &&
        !(uri.scheme == 'http' && localDevelopmentHost)) {
      throw StateError(
        'Use HTTPS for the FinGrow server outside local development.',
      );
    }
    return raw.trim().replaceAll(RegExp(r'/+$'), '');
  }

  static String get baseUrl => _dio.options.baseUrl;

  static void setBaseUrl(String url) {
    _dio.options.baseUrl = _validateBaseUrl(url);
  }

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _configuredBaseUrl(),
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 25),
      sendTimeout: const Duration(seconds: 25),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  static Future<FinGrowBackendHealth> checkHealth() async {
    final url = baseUrl;
    try {
      final response = await _dio.get<Map<String, dynamic>>('/health');
      final data = response.data ?? const <String, dynamic>{};
      return FinGrowBackendHealth(
        ok: data['ok'] == true,
        url: url,
        service: data['service']?.toString(),
        storage: data['storage']?.toString(),
        smtpConfigured: data['smtpConfigured'] == true,
      );
    } catch (error) {
      return FinGrowBackendHealth(
        ok: false,
        url: url,
        error: error.toString(),
      );
    }
  }

  static Future<List<({String symbol, String name, String exchange})>>
  searchIndianMarket(String query, String kind) async {
    final data = await _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/market/search',
        queryParameters: {'q': query, 'kind': kind, 'market': 'india'},
      ),
    );
    if (data['ok'] != true || data['results'] is! List) {
      throw const FormatException('Market search unavailable');
    }
    return [
      for (final item in (data['results'] as List).whereType<Map>())
        if (item['currency'] == 'INR' && item['symbol'] is String)
          (
            symbol: item['symbol'] as String,
            name: item['name']?.toString() ?? '',
            exchange: item['exchange']?.toString() ?? '',
          ),
    ];
  }

  static Future<Map<String, dynamic>> fetchMarketQuotes({
    String? token,
    required List<Map<String, dynamic>> instruments,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/market/quotes',
        data: {'instruments': instruments},
        options: token == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<FinGrowOtpChallenge> requestAccountOtp({
    required String email,
    required String fullName,
    required String currency,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/request',
        data: {
          'email': email,
          'fullName': fullName,
          'currency': currency,
          'purpose': 'account',
        },
      ),
    );
    return FinGrowOtpChallenge(
      result['challengeId'] as String,
      result['expiresInSeconds'] as int? ?? 600,
    );
  }

  static Future<Map<String, String>> deviceMeta() async {
    String deviceId = 'mobile-device';
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString('fingrow.device_id');
      if (existing != null && existing.isNotEmpty) {
        deviceId = existing;
      } else {
        deviceId = const Uuid().v4();
        await prefs.setString('fingrow.device_id', deviceId);
      }
    } catch (_) {}
    return {
      'deviceId': deviceId,
      'deviceName': 'FinGrow Mobile',
      'platform': 'mobile',
    };
  }

  static Future<FinGrowRemoteSession> verifyAccountOtp({
    required String challengeId,
    required String email,
    required String fullName,
    required String password,
    required String code,
  }) async {
    final device = await deviceMeta();
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/verify',
        data: {
          'challengeId': challengeId,
          'email': email,
          'fullName': fullName,
          'password': password,
          'code': code,
          ...device,
        },
      ),
    );
    return FinGrowRemoteSession.fromJson(result);
  }

  static Future<FinGrowOtpChallenge> requestProfileOtp({
    required String token,
    required String email,
    required String profileName,
    required String profileKind,
    required String currency,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/request',
        data: {
          'email': email,
          'purpose': 'profile',
          'profileName': profileName,
          'profileKind': profileKind,
          'currency': currency,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return FinGrowOtpChallenge(
      result['challengeId'] as String,
      result['expiresInSeconds'] as int? ?? 600,
    );
  }

  static Future<FinGrowRemoteSession> verifyProfileOtp({
    required String token,
    required String challengeId,
    required String email,
    required String code,
    String? profileId,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/verify',
        data: {
          'challengeId': challengeId,
          'email': email,
          'code': code,
          'profileId': ?profileId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return FinGrowRemoteSession.fromJson(result);
  }

  static Future<FinGrowLoginResult> signInWithPassword({
    required String email,
    required String password,
    String? twoFactorCode,
    String? twoFactorChallengeId,
    bool requestEmailOtp = false,
  }) async {
    try {
      final device = await deviceMeta();
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/login',
        data: {
          'email': email,
          'password': password,
          if (twoFactorCode != null && twoFactorCode.isNotEmpty)
            'twoFactorCode': twoFactorCode,
          if (twoFactorChallengeId != null && twoFactorChallengeId.isNotEmpty)
            'twoFactorChallengeId': twoFactorChallengeId,
          if (requestEmailOtp) 'requestEmailOtp': true,
          ...device,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      return FinGrowLoginResult(session: FinGrowRemoteSession.fromJson(data));
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['twoFactorRequired'] == true) {
        return FinGrowLoginResult(
          twoFactorRequired: true,
          emailOtpEnabled: body['emailOtpEnabled'] == true,
          totpEnabled: body['totpEnabled'] == true,
          twoFactorChallengeId: body['twoFactorChallengeId']?.toString(),
          error: body['error']?.toString(),
        );
      }
      final message = body is Map && body['error'] is String
          ? body['error'] as String
          : error.response == null
          ? 'The FinGrow server could not be reached. Connect to the internet and try again.'
          : 'Email or password is incorrect.';
      throw StateError(message);
    }
  }

  static Future<void> saveConsent({
    required String token,
    required bool transactionalSms,
    required bool encryptedCloudSync,
    required bool localVault,
    bool thirdPartyAI = false,
  }) async {
    await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/consent',
        data: {
          'version': '2026.11-v1',
          'consents': {
            'transactionalSms': transactionalSms,
            'encryptedCloudSync': encryptedCloudSync,
            'localVault': localVault,
            'thirdPartyAI': thirdPartyAI,
          },
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> getMe(String token) async {
    return _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<void> logout(String token) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/v1/auth/logout',
        data: const <String, dynamic>{},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {

    }
  }

  static Future<void> deleteAccount(String token) async {
    await _request(
      () => _dio.delete<Map<String, dynamic>>(
        '/v1/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<void> withdrawConsent(String token) async {
    await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/consent/withdraw',
        data: const <String, dynamic>{},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> getTwoFactorStatus(String token) async {
    return _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/auth/2fa/status',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> setupTwoFactor(String token) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/2fa/setup',
        data: const <String, dynamic>{},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> enableTwoFactor({
    required String token,
    String? secret,
    String? totpCode,
    required bool emailOtpEnabled,
    required List<String> backupCodes,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/2fa/enable',
        data: {
          'secret': ?secret,
          'totpCode': ?totpCode,
          'emailOtpEnabled': emailOtpEnabled,
          'backupCodes': backupCodes,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> disableTwoFactor({
    required String token,
    required String twoFactorCode,
    String? twoFactorChallengeId,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/2fa/disable',
        data: {
          'twoFactorCode': twoFactorCode,
          'twoFactorChallengeId': ?twoFactorChallengeId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> sendTwoFactorEmailOtp(String token) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/2fa/send-email-otp',
        data: const <String, dynamic>{},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> uploadProfileDocument({
    required String token,
    required String profileId,
    required String id,
    required String title,
    required String category,
    required String fileName,
    required String mimeType,
    required List<int> bytes,
    String extractedSummary = '',
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/documents',
        data: {
          'id': id,
          'title': title,
          'category': category,
          'fileName': fileName,
          'mimeType': mimeType,
          'extractedSummary': extractedSummary,
          'base64Content': base64Encode(bytes),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<List<Map<String, dynamic>>> listProfileDocuments({
    required String token,
    required String profileId,
  }) async {
    final result = await _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/documents',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return (result['documents'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<Map<String, dynamic>?> downloadProfileDocument({
    required String token,
    required String profileId,
    required String docId,
  }) async {
    final result = await _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/documents/${Uri.encodeComponent(docId)}',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    final doc = result['document'];
    return doc is Map ? Map<String, dynamic>.from(doc) : null;
  }

  static Future<void> deleteProfileDocument({
    required String token,
    required String profileId,
    required String docId,
  }) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/documents/${Uri.encodeComponent(docId)}',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> analyzeDocument({
    String? token,
    required String fileName,
    required String mimeType,
    required String docKind,
    required List<int> bytes,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/documents/analyze',
        data: {
          'fileName': fileName,
          'mimeType': mimeType,
          'docKind': docKind,
          'base64Content': base64Encode(bytes),
        },
        options: Options(
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 120),
          headers: token == null ? null : {'Authorization': 'Bearer $token'},
        ),
      ),
    );
  }

  static Future<({bool safe, String? sha256, FinGrowReceiptExtraction? extracted})>
  scanDocument({
    required String token,
    required String fileName,
    required String mimeType,
    required List<int> bytes,
    bool extractReceipt = false,
    String? ocrText,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/documents/scan',
        data: {
          'fileName': fileName,
          'mimeType': mimeType,
          'sizeBytes': bytes.length,
          'base64Content': base64Encode(bytes),
          'extractReceipt': extractReceipt,
          'ocrText': ?ocrText,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 60),
          headers: {'Authorization': 'Bearer $token'},
        ),
      ),
    );
    final extractedJson = result['extracted'];
    return (
      safe: result['safe'] == true,
      sha256: result['sha256']?.toString(),
      extracted: extractedJson is Map
          ? FinGrowReceiptExtraction.fromJson(
              Map<String, dynamic>.from(extractedJson),
            )
          : null,
    );
  }

  static Future<List<FinGrowAiInsight>> fetchAiInsights({
    String? token,
    required Map<String, dynamic> metrics,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/insights/ai',
        data: metrics,
        options: token == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    final list = result['insights'] as List? ?? const [];
    return list
        .whereType<Map>()
        .map((item) => FinGrowAiInsight.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<String> askAiChat({
    String? token,
    required String question,
    required List<Map<String, String>> history,
    required Map<String, dynamic> summary,
    List<String>? attachedDocumentIds,
    List<Map<String, dynamic>>? attachedDocuments,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/insights/chat',
        data: {
          'question': question,
          'history': history,
          'summary': summary,
          if (attachedDocumentIds != null && attachedDocumentIds.isNotEmpty)
            'attachedDocumentIds': attachedDocumentIds,
          if (attachedDocuments != null && attachedDocuments.isNotEmpty)
            'attachedDocuments': attachedDocuments,
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 240),
          headers: token == null ? null : {'Authorization': 'Bearer $token'},
        ),
      ),
    );
    return result['reply']?.toString() ?? 'No response generated.';
  }

  static Future<Map<String, dynamic>> analyzeCardUrl({
    String? token,
    required String url,
    String? nickname,
    String? issuer,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/cards/analyze-url',
        data: {
          'url': url,
          if (nickname != null && nickname.isNotEmpty) 'nickname': nickname,
          if (issuer != null && issuer.isNotEmpty) 'issuer': issuer,
        },
        options: token == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> draftPurchase(String token, String description) =>
      _request(() => _dio.post<Map<String, dynamic>>('/v1/insights/portfolio-draft',
        data: {'description': description}, options: Options(receiveTimeout: const Duration(seconds: 55), headers: {'Authorization': 'Bearer $token'})));

  static Future<Map<String, dynamic>> recoveryRequest(String action, String email,
      Map<String, dynamic> body, {String? token}) async {
    final meta = await deviceMeta();
    return _request(() => _dio.post<Map<String, dynamic>>('/v1/auth/vault-recovery/$action',
      data: {...body, 'email': email, ...meta},
      options: Options(headers: {if (token != null) 'Authorization': 'Bearer $token'})));
  }

  static Future<String> deriveSyncKey(
    String password,
    String saltBase64,
  ) async {
    final salt = base64Decode(saltBase64);
    final key = await VaultCipher().deriveKey(password, salt);
    final bytes = await key.extractBytes();
    return bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();
  }

  static final AesGcm _aesGcm = AesGcm.with256bits();

  static List<int> _decodeHex256(String hex) {
    if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(hex)) {
      throw const FormatException('Invalid 256-bit key material.');
    }
    return [
      for (var i = 0; i < 64; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ];
  }

  static Future<Map<String, dynamic>> encryptEnvelope({
    required Map<String, dynamic> payload,
    required String syncKeyHex,
    required String profileId,
  }) async {
    final iv = _aesGcm.newNonce();
    final box = await _aesGcm.encrypt(
      utf8.encode(jsonEncode(payload)),
      secretKey: SecretKey(_decodeHex256(syncKeyHex)),
      nonce: iv,
      aad: utf8.encode('FinGrow:sync:v1:$profileId'),
    );
    return {
      'formatVersion': 1,
      'iv': base64Encode(iv),
      'ciphertext': base64Encode([...box.cipherText, ...box.mac.bytes]),
    };
  }

  static Future<Map<String, dynamic>> decryptEnvelope({
    required Map<String, dynamic> envelope,
    required String syncKeyHex,
    required String profileId,
  }) async {
    if (envelope['formatVersion'] != 1) {
      throw const FormatException('Unsupported envelope version.');
    }
    final combined = base64Decode(envelope['ciphertext'] as String);
    if (combined.length < 16) {
      throw const FormatException('Incomplete encrypted envelope.');
    }
    final clear = await _aesGcm.decrypt(
      SecretBox(
        combined.sublist(0, combined.length - 16),
        nonce: base64Decode(envelope['iv'] as String),
        mac: Mac(combined.sublist(combined.length - 16)),
      ),
      secretKey: SecretKey(_decodeHex256(syncKeyHex)),
      aad: utf8.encode('FinGrow:sync:v1:$profileId'),
    );
    return Map<String, dynamic>.from(jsonDecode(utf8.decode(clear)) as Map);
  }

  static String generateRecoveryKey() {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final hex = bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join();
    return [for (var i = 0; i < 64; i += 4) hex.substring(i, i + 4)].join('-');
  }

  static List<int> _normalizeRecoveryKeyBytes(String recoveryKey) {
    final hex = recoveryKey.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
    if (hex.length != 64) {
      throw const FormatException('Recovery key must contain 64 hex characters.');
    }
    return [
      for (var i = 0; i < 64; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ];
  }

  static Future<String> wrapSecretWithRecoveryKey({
    required String secret,
    required String recoveryKey,
    required String email,
  }) async {
    final iv = _aesGcm.newNonce();
    final keyBytes = _normalizeRecoveryKeyBytes(recoveryKey);
    final box = await _aesGcm.encrypt(
      utf8.encode(
        jsonEncode({
          'secret': secret,
          'createdAt': DateTime.now().toIso8601String(),
        }),
      ),
      secretKey: SecretKey(keyBytes),
      nonce: iv,
      aad: utf8.encode('FinGrow:recovery:v1:${email.trim().toLowerCase()}'),
    );
    return jsonEncode({
      'formatVersion': 1,
      'iv': base64Encode(iv),
      'ciphertext': base64Encode([...box.cipherText, ...box.mac.bytes]),
    });
  }

  static Future<String> unwrapSecretWithRecoveryKey({
    required String wrappedJson,
    required String recoveryKey,
    required String email,
  }) async {
    final parsed = Map<String, dynamic>.from(jsonDecode(wrappedJson) as Map);
    if (parsed['formatVersion'] != 1) {
      throw const FormatException('Unsupported recovery key payload.');
    }
    final combined = base64Decode(parsed['ciphertext'] as String);
    final clear = await _aesGcm.decrypt(
      SecretBox(
        combined.sublist(0, combined.length - 16),
        nonce: base64Decode(parsed['iv'] as String),
        mac: Mac(combined.sublist(combined.length - 16)),
      ),
      secretKey: SecretKey(_normalizeRecoveryKeyBytes(recoveryKey)),
      aad: utf8.encode('FinGrow:recovery:v1:${email.trim().toLowerCase()}'),
    );
    final data = Map<String, dynamic>.from(jsonDecode(utf8.decode(clear)) as Map);
    final secret = data['secret']?.toString() ?? '';
    if (secret.isEmpty) throw const FormatException('Recovered secret is empty.');
    return secret;
  }

  static Future<Map<String, dynamic>> uploadEncryptedProfileDocument({
    required String token,
    required String profileId,
    required String id,
    required String title,
    required String category,
    required String fileName,
    required String mimeType,
    required int fileSize,
    required Map<String, dynamic> encryptedEnvelope,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/documents',
        data: {
          'id': id,
          'title': title,
          'category': category,
          'fileName': fileName,
          'mimeType': mimeType,
          'fileSize': fileSize,
          'encryptedEnvelope': encryptedEnvelope,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 60),
          headers: {'Authorization': 'Bearer $token'},
        ),
      ),
    );
  }

  static Future<String?> refreshToken(String token) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/refresh',
        data: const <String, dynamic>{},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return result['accessToken']?.toString();
  }

  static Future<List<Map<String, dynamic>>> listSessions(String token) async {
    final device = await deviceMeta();
    final result = await _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/auth/sessions',
        queryParameters: {'deviceId': device['deviceId']},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return (result['sessions'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> revokeSession({
    required String token,
    required String sessionId,
  }) async {
    await _request(
      () => _dio.delete<Map<String, dynamic>>(
        '/v1/auth/sessions/${Uri.encodeComponent(sessionId)}',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> getRecoveryKey(String token) async {
    return _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/auth/recovery-key',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<void> saveRecoveryKey({
    required String token,
    required String recoveryWrappedKey,
  }) async {
    await _request(
      () => _dio.put<Map<String, dynamic>>(
        '/v1/auth/recovery-key',
        data: {'recoveryWrappedKey': recoveryWrappedKey},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<FinGrowOtpChallenge> requestRecoveryOtp(String email) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/request',
        data: {'email': email.trim().toLowerCase(), 'purpose': 'recovery'},
      ),
    );
    return FinGrowOtpChallenge(
      result['challengeId'] as String,
      result['expiresInSeconds'] as int? ?? 600,
    );
  }

  static Future<FinGrowLoginResult> verifyRecoveryOtp({
    required String challengeId,
    required String code,
    required String newPassword,
    String? twoFactorCode,
    String? twoFactorChallengeId,
    String? recoveryWrappedKey,
  }) async {
    try {
      final device = await deviceMeta();
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/verify',
        data: {
          'challengeId': challengeId,
          'code': code,
          'password': newPassword,
          if (twoFactorCode != null && twoFactorCode.isNotEmpty)
            'twoFactorCode': twoFactorCode,
          if (twoFactorChallengeId != null && twoFactorChallengeId.isNotEmpty)
            'twoFactorChallengeId': twoFactorChallengeId,
          if (recoveryWrappedKey != null && recoveryWrappedKey.isNotEmpty)
            'recoveryWrappedKey': recoveryWrappedKey,
          ...device,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      return FinGrowLoginResult(
        session: FinGrowRemoteSession.fromJson(data),
        recoveryWrappedKey: data['recoveryWrappedKey']?.toString(),
      );
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['twoFactorRequired'] == true) {
        return FinGrowLoginResult(
          twoFactorRequired: true,
          emailOtpEnabled: body['emailOtpEnabled'] == true,
          totpEnabled: body['totpEnabled'] == true,
          twoFactorChallengeId: body['twoFactorChallengeId']?.toString(),
          error: body['error']?.toString(),
        );
      }
      final message = body is Map && body['error'] is String
          ? body['error'] as String
          : 'Recovery verification failed.';
      throw StateError(message);
    }
  }

  static Future<Map<String, dynamic>> exportAccountData(String token) async {
    return _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/auth/export',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<void> changePassword({
    String? syncSecretWrap,
    required String token,
    required String currentPassword,
    required String newPassword,
    String? twoFactorCode,
    String? twoFactorChallengeId,
  }) async {
    await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/password/change',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'syncSecretWrap': ?syncSecretWrap,
          if (twoFactorCode != null && twoFactorCode.isNotEmpty)
            'twoFactorCode': twoFactorCode,
          if (twoFactorChallengeId != null && twoFactorChallengeId.isNotEmpty)
            'twoFactorChallengeId': twoFactorChallengeId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<List<String>> regenerateBackupCodes({
    required String token,
    String? twoFactorCode,
    String? twoFactorChallengeId,
  }) async {
    final result = await _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/auth/2fa/backup/regenerate',
        data: {
          if (twoFactorCode != null && twoFactorCode.isNotEmpty)
            'twoFactorCode': twoFactorCode,
          if (twoFactorChallengeId != null && twoFactorChallengeId.isNotEmpty)
            'twoFactorChallengeId': twoFactorChallengeId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return (result['backupCodes'] as List? ?? const [])
        .map((e) => e.toString())
        .toList();
  }

  static Future<Map<String, dynamic>> importInvestmentReport({
    required String token,
    required String fileName,
    required String mimeType,
    required String reportType,
    required List<int> bytes,
  }) async {
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/v1/investments/import-report',
        data: {
          'fileName': fileName,
          'mimeType': mimeType,
          'reportType': reportType,
          'base64Content': base64Encode(bytes),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Map<String, dynamic>> getProfileBiometrics({
    required String token,
    required String profileId,
  }) async {
    return _request(
      () => _dio.get<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/biometrics',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<void> setProfileBiometrics({
    required String token,
    required String profileId,
    required bool enabled,
    String? deviceId,
  }) async {
    await _request(
      () => _dio.put<Map<String, dynamic>>(
        '/v1/profiles/${Uri.encodeComponent(profileId)}/biometrics',
        data: {'enabled': enabled, 'deviceId': ?deviceId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  static Future<Response<T>> authenticated<T>(
    String token,
    String path, {
    String method = 'GET',
    Object? data,
  }) async {
    return _dio.request<T>(
      path,
      data: data,
      options: Options(
        method: method,
        headers: {'Authorization': 'Bearer $token'},
      ),
    );
  }

  static Future<Map<String, dynamic>> _request(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final response = await request();
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      final body = error.response?.data;
      final message = body is Map && body['error'] is String
          ? body['error'] as String
          : error.response == null
          ? 'The FinGrow server could not be reached. Connect to the internet and try again.'
          : 'The FinGrow server could not complete the request.';
      throw StateError(message);
    }
  }
}
