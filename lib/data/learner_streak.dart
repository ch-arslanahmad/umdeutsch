import 'learner_progress.dart';

/// Local calendar activity for the learner's shared daily streak.
class LearnerStreak {
  LearnerStreak({LearnerProgress? progress})
    : _progress = progress ?? LearnerProgress();
  final LearnerProgress _progress;
  Future<Set<String>> activityDates() async => (await _progress.read()).dates;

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

  Future<bool> recordQualifyingActivity({DateTime? now}) {
    final date = dateKey(now ?? DateTime.now());
    return _progress.update((record) => credit(record, date));
  }

  static bool credit(LearnerRecord record, String date) {
    if (!record.dates.add(date)) return false;
    record.pendingDate = date;
    return true;
  }

  static String dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
