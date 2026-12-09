import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';


class EncryptedPayload {
  const EncryptedPayload({
    required this.ciphertext,
    required this.iv,
    required this.salt,
    required this.iterations,
    required this.formatVersion,
  });

  final Uint8List ciphertext;
  final Uint8List iv;
  final Uint8List salt;
  final int iterations;
  final int formatVersion;

  Map<String, dynamic> toJson({String? email}) => {
        'format': formatVersion,
        'iterations': iterations,
        'salt': base64Encode(salt),
        'iv': base64Encode(iv),
        'ciphertext': base64Encode(ciphertext),
        'email': ?email,
      };

  factory EncryptedPayload.fromJson(Map<String, dynamic> json) {
    return EncryptedPayload(
      formatVersion: json['format'] as int? ?? 1,
      iterations: json['iterations'] as int? ?? 600000,
      salt: base64Decode(json['salt'] as String),
      iv: base64Decode(json['iv'] as String),
      ciphertext: base64Decode(json['ciphertext'] as String),
    );
  }
}


class VaultCipher {
  VaultCipher({
    int? iterations,
  }) : iterations = iterations ?? defaultIterations;

  static const int defaultIterations = 600000;
  static const int formatVersion = 1;

  final int iterations;
  final AesGcm _aesGcm = AesGcm.with256bits();


  static const MethodChannel _cryptoChannel = MethodChannel('com.fingrow.app/crypto');


  Future<SecretKey> deriveKey(String password, Uint8List salt) async {
    final derived = await _deriveBytes(password, salt);
    return SecretKey(derived);
  }

  Future<List<int>> _deriveBytes(String password, Uint8List salt) async {
    try {
      final encoded = await _cryptoChannel.invokeMethod<String>('pbkdf2Sha256', {
        'password': password,
        'salt': base64Encode(salt),
        'iterations': iterations,
        'bits': 256,
      });
      if (encoded != null && encoded.isNotEmpty) return base64Decode(encoded);
    } catch (_) {

    }
    final iterationCount = iterations;
    return Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterationCount,
        bits: 256,
      );
      final key = await pbkdf2.deriveKey(
        secretKey: SecretKey(utf8.encode(password)),
        nonce: salt,
      );
      return key.extractBytes();
    });
  }


  Uint8List generateSalt() {
    final random = math.Random.secure();
    return Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
  }


  Uint8List generateIV() {
    return Uint8List.fromList(_aesGcm.newNonce());
  }


  Future<EncryptedPayload> encrypt({
    required String plaintext,
    required SecretKey key,
    required Uint8List salt,
    required String email,
  }) async {
    final iv = generateIV();
    final aad = utf8.encode('FinGrow:v$formatVersion:$email');
    final plainBytes = utf8.encode(plaintext);

    final secretBox = await _aesGcm.encrypt(
      plainBytes,
      secretKey: key,
      nonce: iv,
      aad: aad,
    );


    final combinedCiphertext = Uint8List(secretBox.cipherText.length + secretBox.mac.bytes.length);
    combinedCiphertext.setRange(0, secretBox.cipherText.length, secretBox.cipherText);
    combinedCiphertext.setRange(
      secretBox.cipherText.length,
      combinedCiphertext.length,
      secretBox.mac.bytes,
    );

    return EncryptedPayload(
      ciphertext: combinedCiphertext,
      iv: iv,
      salt: salt,
      iterations: iterations,
      formatVersion: formatVersion,
    );
  }


  Future<String> decrypt({
    required EncryptedPayload payload,
    required SecretKey key,
    required String email,
  }) async {
    final aad = utf8.encode('FinGrow:v${payload.formatVersion}:$email');
    final combined = payload.ciphertext;

    if (combined.length < 16) {
      throw ArgumentError('Ciphertext is too short to contain a valid authentication tag.');
    }


    final cipherTextLength = combined.length - 16;
    final cipherText = combined.sublist(0, cipherTextLength);
    final macBytes = combined.sublist(cipherTextLength);

    final secretBox = SecretBox(
      cipherText,
      nonce: payload.iv,
      mac: Mac(macBytes),
    );

    final clearBytes = await _aesGcm.decrypt(
      secretBox,
      secretKey: key,
      aad: aad,
    );

    return utf8.decode(clearBytes);
  }
}
