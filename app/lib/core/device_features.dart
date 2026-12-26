import 'package:flutter/foundation.dart';

/// Whether this device gets workout alarms: phones only, never TVs or browsers.
///
/// Every alarm screen and call must be behind this check. [isTv] comes from the
/// platform, because Android TV also reports itself as Android.
bool supportsAlarms({
  required TargetPlatform platform,
  required bool isTv,
  bool isWeb = kIsWeb,
}) =>
    !isWeb &&
    !isTv &&
    (platform == TargetPlatform.android || platform == TargetPlatform.iOS);
