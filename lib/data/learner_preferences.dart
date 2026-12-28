import 'package:shared_preferences/shared_preferences.dart';

class LearnerPreferences {
  LearnerPreferences({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _displayNameKey = 'learner.displayName';
  static const _welcomeCompletedKey = 'learner.welcomeCompleted';
  static const _localeKey = 'learner.locale';

  final SharedPreferencesAsync _preferences;

  Future<bool> hasCompletedWelcome() async {
    return await _preferences.getBool(_welcomeCompletedKey) ?? false;
  }

  Future<String?> getDisplayName() {
    return _preferences.getString(_displayNameKey);
  }

  Future<void> completeWelcome(String displayName) async {
    final name = displayName.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Must not be blank',
      );
    }

    await _preferences.setString(_displayNameKey, name);
    await _preferences.setBool(_welcomeCompletedKey, true);
  }

  Future<String> getLocale() async {
    return await _preferences.getString(_localeKey) ?? 'en';
  }

  Future<void> setLocale(String locale) async {
    if (locale != 'en' && locale != 'de') {
      throw ArgumentError.value(
        locale,
        'locale',
        'Must be either "en" or "de"',
      );
    }
    await _preferences.setString(_localeKey, locale);
  }
}
