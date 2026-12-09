import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/core/encryption/vault_cipher.dart';

void main() {
  group('VaultCipher', () {
    test('encrypts and decrypts state accurately with authenticated AAD', () async {

      final cipher = VaultCipher(iterations: 1000);
      final salt = Uint8List.fromList(List<int>.generate(16, (i) => i + 1));
      const password = 'SuperSecretMasterPassword123!';
      const email = 'harish@fingrow.local';
      const testStateJson = '{"version":1,"accounts":[],"netWorthMinor":184256000}';

      final key = await cipher.deriveKey(password, salt);
      final encrypted = await cipher.encrypt(
        plaintext: testStateJson,
        key: key,
        salt: salt,
        email: email,
      );

      expect(encrypted.ciphertext.length, greaterThan(16));
      expect(encrypted.iv.length, 12);

      final decrypted = await cipher.decrypt(
        payload: encrypted,
        key: key,
        email: email,
      );

      expect(decrypted, testStateJson);
      final decodedMap = jsonDecode(decrypted) as Map<String, dynamic>;
      expect(decodedMap['netWorthMinor'], 184256000);
    });

    test('fails decryption when password or email (AAD) is wrong', () async {
      final cipher = VaultCipher(iterations: 1000);
      final salt = Uint8List.fromList(List<int>.generate(16, (i) => i + 1));
      const password = 'CorrectPassword123!';
      const wrongPassword = 'WrongPassword456!';
      const email = 'user@fingrow.local';

      final key = await cipher.deriveKey(password, salt);
      final encrypted = await cipher.encrypt(
        plaintext: 'sensitive financial data',
        key: key,
        salt: salt,
        email: email,
      );

      final wrongKey = await cipher.deriveKey(wrongPassword, salt);


      expect(
        () => cipher.decrypt(payload: encrypted, key: wrongKey, email: email),
        throwsA(isA<Exception>()),
      );


      expect(
        () => cipher.decrypt(payload: encrypted, key: key, email: 'imposter@fingrow.local'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
