import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How fast the reps are counted, compared with each exercise's own rhythm.
enum Pace {
  slow(0.7),
  normal(1),
  fast(1.35);

  const Pace(this.speed);
  final double speed;
}

class WorkoutSettings extends ChangeNotifier {
  WorkoutSettings._(this._prefs)
    : _pace =
          Pace.values.asNameMap()[_prefs.getString(_paceKey)] ?? Pace.normal,
      _voice = _prefs.getBool(_voiceKey) ?? false,
      _countdown = _prefs.getInt(_countdownKey) ?? countdowns.first;

  static const _paceKey = 'pace', _voiceKey = 'voice';
  static const _countdownKey = 'countdown';

  /// The choices for [countdown].
  static const countdowns = [3, 5, 10];

  static Future<WorkoutSettings> load() async => WorkoutSettings._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_paceKey, _voiceKey, _countdownKey},
      ),
    ),
  );

  final SharedPreferencesWithCache _prefs;

  Pace _pace;
  Pace get pace => _pace;
  set pace(Pace value) {
    _pace = value;
    notifyListeners();
    _prefs.setString(_paceKey, value.name);
  }

  /// Seconds to get into position after Start.
  int _countdown;
  int get countdown => _countdown;
  set countdown(int value) {
    _countdown = value;
    notifyListeners();
    _prefs.setInt(_countdownKey, value);
  }

  /// Whether to listen for voice commands on the exercise screen.
  bool _voice;
  bool get voice => _voice;
  set voice(bool value) {
    _voice = value;
    notifyListeners();
    _prefs.setBool(_voiceKey, value);
  }
}
