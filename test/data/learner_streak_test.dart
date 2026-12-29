import 'package:flutter_test/flutter_test.dart';
import 'package:umdeutsch/data/learner_streak.dart';

void main() {
  group('LearnerStreak.countForDates', () {
    final today = DateTime(2027, 1, 1, 18);
    const previousDays = {'2026-12-30', '2026-12-31'};

    test('keeps yesterday’s run while today is pending', () {
      expect(LearnerStreak.countForDates(previousDays, today), 2);
    });

    test('counts today across a year boundary and stops at a gap', () {
      const dates = {...previousDays, '2026-12-28', '2027-01-01'};
      expect(LearnerStreak.countForDates(dates, today), 3);
    });

    test('a missed day breaks the run until a new activity', () {
      final tomorrow = DateTime(2027, 1, 2);
      expect(LearnerStreak.countForDates(previousDays, tomorrow), 0);
      expect(
        LearnerStreak.countForDates({...previousDays, '2027-01-02'}, tomorrow),
        1,
      );
    });
  });
}
