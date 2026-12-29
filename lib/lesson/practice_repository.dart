import '../data/learner_progress.dart';
import '../data/learner_streak.dart';
import 'lesson_question.dart';
import 'lesson_repository.dart';
import 'lesson_session.dart';

/// One short, discardable round. It shares the lesson-player interface but
/// never writes a lesson draft, lesson receipt, distinct completion or XP.
class PracticeRepository implements LessonRepository {
  PracticeRepository({required this.progress, required this.isMissedReview});

  final LearnerProgress progress;
  final bool isMissedReview;
  LessonSession? _session;
  String? _acknowledgedSessionId;

  @override
  Future<LessonSession?> loadSession(
    String lessonId,
    List<LessonQuestion> questions,
  ) async => _session?.lessonId == lessonId ? _session : null;

  @override
  Future<void> saveSession(
    LessonSession session, {
    String? activityDate,
  }) async {
    if (activityDate != null) {
      await progress.update((record) {
        LearnerStreak.credit(record, activityDate);
      });
    }
    _session = session;
  }

  @override
  Future<LessonCompletion> completeLesson(LessonResult result) async {
    final record = await progress.read();
    return LessonCompletion(
      newlyCompleted: false,
      xpAwarded: 0,
      totalXp: record.totalXp,
    );
  }

  @override
  Future<void> acknowledge(LessonResult result) async {
    if (_acknowledgedSessionId == result.sessionId) return;
    final session = _session;
    if (session == null ||
        session.sessionId != result.sessionId ||
        session.phase != LessonSessionPhase.complete) {
      throw StateError('No matching completed practice session');
    }
    final eligibleIds = {
      for (final q in session.questions)
        if (q.scored &&
            session.progress[q.id]?.attempts.isNotEmpty == true &&
            !session.progress[q.id]!.attempts.any(
              (attempt) => attempt.outcome == LessonAttemptOutcome.skipped,
            ))
          q.id,
    };
    await progress.update((record) {
      // A missed-question round resolves every eligible item before result.
      // An ordinary round retains any new first-attempt misses for review.
      record.missedQuestionIds.removeAll(
        isMissedReview
            ? eligibleIds
            : eligibleIds.difference(result.missedQuestionIds),
      );
      if (!isMissedReview) {
        record.missedQuestionIds.addAll(result.missedQuestionIds);
      }
      // Preserve any earned date while an earlier lesson receipt is pending.
      if (record.pendingDate != null && record.receipt == null) {
        record.celebration = record.pendingDate;
        record.pendingDate = null;
      }
    });
    _acknowledgedSessionId = result.sessionId;
    _session = null;
  }
}
