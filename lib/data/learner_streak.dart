import 'package:shared_preferences/shared_preferences.dart';

/// Local calendar activity for the learner's shared daily streak.
class LearnerStreak {
  LearnerStreak({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;
  static const _activityKey = 'learner.qualifyingActivityDates';

  Future<Set<String>> activityDates() async =>
      (await _preferences.getStringList(_activityKey) ?? const []).toSet();

  Future<int> currentCount({DateTime? now}) async {
    final dates = await activityDates();
    return countForDates(dates, now ?? DateTime.now());
  }

  static int countForDates(Set<String> dates, DateTime now) {
    // Use the local calendar fields without daylight-saving offsets.
    final today = DateTime.utc(now.year, now.month, now.day);
    var cursor = dates.contains(dateKey(today))
        ? today
        : today.subtract(const Duration(days: 1));
    var count = 0;
    while (dates.contains(dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  Future<void> recordQualifyingActivity({DateTime? now}) async {
    final dates = await activityDates();
    dates.add(dateKey(now ?? DateTime.now()));
    await _preferences.setStringList(_activityKey, dates.toList()..sort());
  }

  static String dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
