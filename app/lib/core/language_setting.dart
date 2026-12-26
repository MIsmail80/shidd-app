import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language picked in the app; null follows the phone's language.
class LanguageSetting extends ValueNotifier<Locale?> {
  LanguageSetting._(this._prefs, super.value);

  static const _key = 'language';

  final SharedPreferencesWithCache _prefs;

  static Future<LanguageSetting> load() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {_key}),
    );
    final code = prefs.getString(_key);
    return LanguageSetting._(prefs, code == null ? null : Locale(code));
  }

  Future<void> choose(Locale? locale) async {
    value = locale;
    if (locale == null) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(_key, locale.languageCode);
    }
  }
}
