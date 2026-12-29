import 'package:shared_preferences/shared_preferences.dart';

class LearnerProgress {
  final _preferences = SharedPreferencesAsync();
  static const _completedLessonIds = 'learner.completedLessonIds';
  static const _learnedVocabularyIds = 'learner.learnedVocabularyIds';

  // Returns the first lesson id that has not been completed yet
  // null if all lessons are completed.
  String? getCurrentLessonId(List<String> lessonIds, Set<String> completedIds) {
    for (final id in lessonIds) {
      if (!completedIds.contains(id)) return id;
    }
    return null;
  }

  Future<Set<String>> getCompletedLessonsIds() async {
    final ids = await _preferences.getStringList(_completedLessonIds) ?? [];
    return ids.toSet();
  }

  Future<void> saveCompletedLessonIds(Set<String> ids) async {
    await _preferences.setStringList(_completedLessonIds, ids.toList());
  }

  Future<void> markLessonCompleted(String lessonId) async {
    final ids = await getCompletedLessonsIds();

    if (ids.add(lessonId)) {
      await saveCompletedLessonIds(ids);
    }
  }

  Future<Set<String>> getLearnedVocabularyIds() async =>
      (await _preferences.getStringList(_learnedVocabularyIds) ?? []).toSet();

  Future<void> markVocabularyLearned(Iterable<String> ids) async {
    final learned = await getLearnedVocabularyIds();
    learned.addAll(ids);
    await _preferences.setStringList(_learnedVocabularyIds, learned.toList());
  }
}
