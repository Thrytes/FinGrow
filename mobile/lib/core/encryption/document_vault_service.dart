import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';


abstract final class DocumentVaultService {
  static const _magic = [0x46, 0x47, 0x44, 0x4F, 0x43, 0x31, 0x0A];
  static const _nonceLength = 12;
  static const _tagLength = 16;
  static final _cipher = AesGcm.with256bits();

  static Future<File> encryptAndStore({
    required Uint8List clearBytes,
    required String documentId,
    required String profileId,
    required String databaseKey,
    String? storageName,
  }) async {
    final keyBytes = _decodeKey(databaseKey);
    final nonce = _cipher.newNonce();
    final secretBox = await _cipher.encrypt(
      clearBytes,
      secretKey: SecretKey(keyBytes),
      nonce: nonce,
      aad: _aad(profileId, documentId),
    );
    final envelope = Uint8List.fromList([
      ..._magic,
      ...nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);

    final documentsFolder = await _documentsFolder();
    final safeStorageName = storageName ?? documentId;
    if (!RegExp(r'^[A-Za-z0-9_-]{1,180}$').hasMatch(safeStorageName)) {
      throw ArgumentError('The document storage name is invalid.');
    }
    final target = File(p.join(documentsFolder.path, '$safeStorageName.fgd'));
    await target.writeAsBytes(envelope, flush: true);
    return target;
  }

  static Future<Uint8List> decrypt({
    required String encryptedPath,
    required String documentId,
    required String profileId,
    required String databaseKey,
  }) async {
    final envelope = await File(encryptedPath).readAsBytes();
    final headerLength = _magic.length + _nonceLength;
    if (envelope.length < headerLength + _tagLength ||
        !_startsWithMagic(envelope)) {
      throw const FormatException(
        'This file is not a supported FinGrow document.',
      );
    }

    final nonce = envelope.sublist(_magic.length, headerLength);
    final authenticatedPayload = envelope.sublist(headerLength);
    final ciphertextEnd = authenticatedPayload.length - _tagLength;
    final secretBox = SecretBox(
      authenticatedPayload.sublist(0, ciphertextEnd),
      nonce: nonce,
      mac: Mac(authenticatedPayload.sublist(ciphertextEnd)),
    );
    final clear = await _cipher.decrypt(
      secretBox,
      secretKey: SecretKey(_decodeKey(databaseKey)),
      aad: _aad(profileId, documentId),
    );
    return Uint8List.fromList(clear);
  }

  static Future<void> delete(String encryptedPath) async {
    final folder = await _documentsFolder();
    final file = File(encryptedPath).absolute;
    if (!await file.exists()) return;
    final parent = file.parent.path;
    if (p.normalize(parent) != p.normalize(folder.path)) {
      throw StateError(
        'Refusing to delete a file outside the FinGrow document vault.',
      );
    }
    await file.delete();
  }

  static Future<Directory> _documentsFolder() async {
    final appFolder = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(appFolder.path, 'vault', 'documents'));
    await folder.create(recursive: true);
    return folder;
  }

  static List<int> _decodeKey(String key) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
      throw ArgumentError('The local vault key is invalid.');
    }
    return [
      for (var index = 0; index < key.length; index += 2)
        int.parse(key.substring(index, index + 2), radix: 16),
    ];
  }

  static List<int> _aad(String profileId, String documentId) =>
      'FinGrow:document:v1:$profileId:$documentId'.codeUnits;

  static bool _startsWithMagic(List<int> bytes) {
    for (var index = 0; index < _magic.length; index++) {
      if (bytes[index] != _magic[index]) return false;
    }
    return true;
  }
}
