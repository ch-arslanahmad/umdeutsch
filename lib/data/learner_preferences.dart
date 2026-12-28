import 'package:shared_preferences/shared_preferences.dart';

class LearnerPreferences {
  LearnerPreferences({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _displayNameKey = 'learner.displayName';
  static const _welcomeCompletedKey = 'learner.welcomeCompleted';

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
}
