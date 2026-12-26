import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Phone features written in Kotlin (see MainActivity.kt). iOS has none yet.
abstract final class Device {
  static const _channel = MethodChannel('shidd/device');
  static const _voice = EventChannel('shidd/voice');

  static bool get _available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Stops the screen from turning off by itself.
  static Future<void> keepAwake(bool on) async {
    if (_available) await _channel.invokeMethod<void>('keepAwake', on);
  }

  static Future<bool> voiceSupported() async =>
      _available &&
      (await _channel.invokeMethod<bool>('voiceSupported') ?? false);

  /// What is heard while there is a listener. Null means it is ready to hear.
  /// Fails with a [PlatformException]; the code says why.
  static Stream<Heard?> heard() => _voice.receiveBroadcastStream().map((event) {
    if (event is! Map) return null;
    return (text: event['text'] as String, last: event['final'] as bool);
  });
}

/// The words so far, and whether this sentence is finished.
typedef Heard = ({String text, bool last});
