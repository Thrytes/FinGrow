import 'package:flutter/services.dart';

class PickedVaultBackup {
  const PickedVaultBackup({required this.name, required this.content});

  final String name;
  final String content;
}


abstract final class VaultBackupChannel {
  static const _channel = MethodChannel('com.fingrow.app/vault_backup');

  static Future<String?> save({
    required String fileName,
    required String content,
  }) {
    return _channel.invokeMethod<String>('saveBackup', {
      'fileName': fileName,
      'content': content,
    });
  }

  static Future<PickedVaultBackup?> pick() async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      'pickBackup',
    );
    if (result == null) return null;
    final name = result['name'];
    final content = result['content'];
    if (name is! String || content is! String || content.isEmpty) {
      throw const FormatException(
        'The selected file is not a valid backup file.',
      );
    }
    return PickedVaultBackup(name: name, content: content);
  }
}
