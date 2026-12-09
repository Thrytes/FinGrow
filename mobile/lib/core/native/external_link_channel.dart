import 'package:flutter/services.dart';


abstract final class ExternalLinkChannel {
  static const thrytesGithubUrl = 'https://github.com/Thrytes';

  static const _channel = MethodChannel('com.fingrow.app/links');

  static Future<void> open(String url) async {
    try {
      await _channel.invokeMethod<bool>('openUrl', {'url': url});
    } on PlatformException {

    } on MissingPluginException {

    }
  }
}
