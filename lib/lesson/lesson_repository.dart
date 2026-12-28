import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import 'lesson_question.dart';
import 'lesson_session.dart';

abstract interface class LessonRepository {
  Future<LessonSession?> loadSession(
    String lessonId,
    String sessionId,
    List<LessonQuestion> questions,
  );
  Future<void> saveSession(LessonSession session);
  Future<LessonCompletion> completeLesson(LessonResult result);
  Future<Set<String>> completedLessonIds();
  Future<int> totalXp();
  Future<void> clearSession(String lessonId);
}

class LessonCompletion {
  const LessonCompletion({
    required this.newlyCompleted,
    required this.xpAwarded,
    required this.totalXp,
  });

  final bool newlyCompleted;
  final int xpAwarded;
  final int totalXp;
}

class SharedPreferencesLessonRepository implements LessonRepository {
  SharedPreferencesLessonRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;
  static const _completedKey = 'lesson.completedLessonIds';
  static const _xpKey = 'lesson.xpTotal';
  static const _sessionsKey = 'lesson.sessions';
  static const _awardsKey = 'lesson.xpAwards';

  @override
  Future<LessonSession?> loadSession(
    String lessonId,
    String sessionId,
    List<LessonQuestion> questions,
  ) async {
    final raw = await _readSessions();
    final value = raw[lessonId];
    if (value is! Map || value['sessionId'] != sessionId) return null;
    final progress = <String, LessonQuestionProgress>{};
    final rawProgress = value['progress'];
    if (rawProgress is Map) {
      for (final entry in rawProgress.entries) {
        if (entry.value is! List) continue;
        final attempts = <LessonQuestionAttempt>[];
        for (final item in entry.value as List) {
          if (item is! Map) continue;
          attempts.add(
            LessonQuestionAttempt(
              outcome: LessonAttemptOutcome.values.byName(
                item['outcome'] as String,
              ),
              answer: item['answer'] as String?,
              isCorrection: item['correction'] as bool? ?? false,
            ),
          );
        }
        progress[entry.key as String] = LessonQuestionProgress(
          questionId: entry.key as String,
          attempts: attempts,
        );
      }
    }
    final rawDrafts = value['drafts'];
    final drafts = rawDrafts is Map
        ? rawDrafts.map(
            (key, value) => MapEntry(key as String, value as String?),
          )
        : <String, String?>{};
    return LessonSession(
      lessonId: lessonId,
      sessionId: sessionId,
      questions: questions,
      drafts: drafts,
      progress: progress,
      correctionQueue: (value['queue'] as List? ?? const []).cast<String>(),
      position: value['position'] as int? ?? 0,
      phase: LessonSessionPhase.values.byName(
        value['phase'] as String? ?? 'firstPass',
      ),
    );
  }

  @override
  Future<void> saveSession(LessonSession session) async {
    final sessions = await _readSessions();
    sessions[session.lessonId] = {
      'sessionId': session.sessionId,
      'position': session.position,
      'phase': session.phase.name,
      'drafts': session.drafts,
      'queue': session.correctionQueue,
      'progress': session.progress.map(
        (id, value) => MapEntry(
          id,
          value.attempts
              .map(
                (attempt) => {
                  'outcome': attempt.outcome.name,
                  'answer': attempt.answer,
                  'correction': attempt.isCorrection,
                },
              )
              .toList(),
        ),
      ),
    };
    await _preferences.setString(_sessionsKey, jsonEncode(sessions));
  }

  @override
  Future<LessonCompletion> completeLesson(LessonResult result) async {
    final completed = await completedLessonIds();
    final awardsRaw = await _preferences.getString(_awardsKey);
    final awards = awardsRaw == null
        ? <String, dynamic>{}
        : jsonDecode(awardsRaw) as Map<String, dynamic>;
    final isNew = completed.add(result.lessonId);
    var awarded = 0;
    if (isNew &&
        result.eligibleScoredCount > 0 &&
        !awards.containsKey(result.lessonId)) {
      final fraction = result.firstTryCorrectCount / result.eligibleScoredCount;
      awarded = math.max(5, (20 * fraction).round());
      awards[result.lessonId] = awarded;
    }
    await _preferences.setStringList(_completedKey, completed.toList());
    await _preferences.setString(_awardsKey, jsonEncode(awards));
    final total = awards.values.fold<int>(
      0,
      (sum, value) => sum + (value as num).toInt(),
    );
    await _preferences.setInt(_xpKey, total);
    await clearSession(result.lessonId);
    return LessonCompletion(
      newlyCompleted: isNew,
      xpAwarded: awarded,
      totalXp: total,
    );
  }

  @override
  Future<Set<String>> completedLessonIds() async =>
      (await _preferences.getStringList(_completedKey) ?? const []).toSet();

  @override
  Future<int> totalXp() async => await _preferences.getInt(_xpKey) ?? 0;

  @override
  Future<void> clearSession(String lessonId) async {
    final sessions = await _readSessions();
    sessions.remove(lessonId);
    await _preferences.setString(_sessionsKey, jsonEncode(sessions));
  }

  Future<Map<String, dynamic>> _readSessions() async {
    final raw = await _preferences.getString(_sessionsKey);
    return raw == null
        ? <String, dynamic>{}
        : (jsonDecode(raw) as Map).cast<String, dynamic>();
  }
}
