import 'package:flutter/services.dart';

const _channel = MethodChannel('bhairava/vibrate');

/// Vibrates the phone directly. The system "touch feedback" switch does not
/// affect it. Silently does nothing where there is no vibrator (tests, web).
Future<void> pulse(int milliseconds) async {
  try {
    await _channel.invokeMethod<void>('pulse', {'ms': milliseconds});
  } on PlatformException {
    // No vibrator available.
  } on MissingPluginException {
    // Not running on Android.
  }
}
