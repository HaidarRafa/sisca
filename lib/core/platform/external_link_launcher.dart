import 'package:flutter/services.dart';

/// Opens an external web link on Android without a third-party plugin.
class ExternalLinkLauncher {
  ExternalLinkLauncher._();

  static const MethodChannel _channel = MethodChannel('sisca/external-links');

  static Future<void> open(Uri uri) async {
    await _channel.invokeMethod<void>('openUrl', uri.toString());
  }
}
