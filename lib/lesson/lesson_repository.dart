import 'dart:math' as math;

import '../data/learner_progress.dart';
import '../data/learner_streak.dart';
import 'lesson_catalog.dart';
import 'lesson_question.dart';
import 'lesson_session.dart';

abstract interface class LessonRepository {
  Future<LessonSession?> loadSession(
    String lessonId,
    List<LessonQuestion> questions,
  );
  Future<void> saveSession(LessonSession session, {String? activityDate});
  Future<LessonCompletion> completeLesson(LessonResult result);
  Future<void> acknowledge(LessonResult result);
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
  SharedPreferencesLessonRepository({LearnerProgress? progress})
    : _store = progress ?? LearnerProgress();
  final LearnerProgress _store;

  @override
  Future<LessonSession?> loadSession(
    String lessonId,
    List<LessonQuestion> questions,
  ) async {
    final raw = (await _store.read()).sessions;
    final value = raw[lessonId];
    if (value is! Map) return null;
    // Keep an in-flight legacy assessment's content and token IDs stable.
    if (lessonId == 'cafe' &&
        (value['contentVersion'] == 1 || !value.containsKey('question'))) {
      questions = [
        for (final q in questions)
          if (q.id == 'cafe-written')
            LessonQuestion(
              id: q.id,
              type: q.type,
              prompt: const LessonText(
                en: 'Translate “No, thank you.”',
                de: 'Übersetze „No, thank you.“ ins Deutsche.',
              ),
              acceptedAnswers: ['Nein, danke.', 'Nein danke'],
            )
          else if (q.id == 'cafe-bank')
            LessonQuestion(
              id: q.id,
              type: q.type,
              prompt: const LessonText(
                en: 'Build “I would like a tea, please.” in German.',
                de: 'Bilde „I would like a tea, please.“ auf Deutsch.',
              ),
              choices: ['Ich', 'möchte', 'bitte', 'einen', 'Tee.'],
              acceptedAnswers: [
                'Ich möchte bitte einen Tee.',
                'Ich möchte einen Tee, bitte.',
              ],
            )
          else
            q,
      ];
    }
    final sessionId = value['sessionId'] as String;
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
    final phase = LessonSessionPhase.values.byName(
      value['phase'] ?? 'firstPass',
    );
    final queue = List<String>.from(value['queue'] ?? []);
    final index = questions.indexWhere((q) => q.id == value['question']);
    final oldPosition = value['position'] as int? ?? 0;
    final oldQuestion = questions
        .where((q) => !q.guided)
        .elementAtOrNull(oldPosition);
    final position = index >= 0
        ? index
        : oldQuestion == null
        ? oldPosition
        : questions.indexOf(oldQuestion);
    final current = phase == LessonSessionPhase.corrections
        ? queue.firstOrNull
        : phase == LessonSessionPhase.firstPass
        ? questions.elementAtOrNull(position)?.id
        : null;
    if (phase != LessonSessionPhase.complete && current == null) {
      throw const FormatException('Invalid lesson position');
    }
    if (queue.any((id) => !questions.any((q) => q.id == id))) {
      throw const FormatException('Invalid correction question');
    }
    final feedback = value['feedback'];
    if (!value.containsKey('feedback')) {
      // Legacy sessions stored Almost in the queue before the guided retry.
      if (phase == LessonSessionPhase.firstPass &&
          progress[current]?.attempts.length == 1 &&
          progress[current]?.firstAttempt?.outcome ==
              LessonAttemptOutcome.almost) {
        queue.remove(current);
      }
    }
    return LessonSession(
      lessonId: lessonId,
      sessionId: sessionId,
      questions: questions,
      drafts: drafts,
      progress: progress,
      correctionQueue: queue,
      position: position,
      phase: phase,
      teachingDetails: value['details'] ?? false,
      feedback: feedback != null
          ? LessonAttemptOutcome.values.byName(feedback)
          : !value.containsKey('feedback') &&
                phase == LessonSessionPhase.firstPass
          ? progress[current]?.attempts.lastOrNull?.outcome
          : null,
    );
  }

  @override
  Future<void> saveSession(LessonSession session, {String? activityDate}) =>
      _store.update((record) {
        if (activityDate != null) LearnerStreak.credit(record, activityDate);
        record.sessions[session.lessonId] = {
          'contentVersion':
              session.lessonId == 'cafe' &&
                  session.questions.any(
                    (q) => q.id == 'cafe-bank' && q.choices.first == 'Ich',
                  )
              ? 1
              : 2,
          'question': session.currentQuestion?.id,
          'feedback': session.feedback?.name,
          'details': session.teachingDetails,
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
      });

  @override
  Future<LessonCompletion> completeLesson(LessonResult result) {
    final date = LearnerStreak.dateKey(DateTime.now());
    return _store.update((record) {
      final id = result.lessonId;
      final pending = record.receipt;
      if (pending != null) {
        if (pending['session'] != result.sessionId) {
          throw StateError('Unacknowledged lesson');
        }
        return LessonCompletion(
          newlyCompleted: false,
          xpAwarded: pending['xp'],
          totalXp: record.totalXp,
        );
      }
      final session = record.sessions[id];
      if (session == null ||
          session['sessionId'] != result.sessionId ||
          session['phase'] != 'complete') {
        return LessonCompletion(
          newlyCompleted: false,
          xpAwarded: 0,
          totalXp: record.totalXp,
        );
      }
      final first = record.completed.add(id);
      var xp = 0;
      if (result.eligibleScoredCount > 0) {
        if (first) {
          xp = math.max(5, (20 * result.accuracy!).round());
          record.awards[id] = xp;
        }
        final vocabulary = LessonCatalog.find(id)?.vocabulary ?? const [];
        record.vocabulary.addAll(vocabulary.map((word) => word.id));
        LearnerStreak.credit(record, date);
      }
      if (first && record.completed.length == 3 && !record.switched) {
        record.switched = true;
        record.locale = 'de';
        record.notice = true;
      }
      record.receipt = {'lesson': id, 'session': result.sessionId, 'xp': xp};
      return LessonCompletion(
        newlyCompleted: first,
        xpAwarded: xp,
        totalXp: record.totalXp,
      );
    });
  }

  @override
  Future<void> acknowledge(LessonResult result) => _store.update((record) {
    if (record.receipt?['session'] != result.sessionId) return;
    record.missedQuestionIds.addAll(result.missedQuestionIds);
    record.sessions.remove(result.lessonId);
    record.receipt = null;
    record.celebration = record.pendingDate;
    record.pendingDate = null;
  });
}
