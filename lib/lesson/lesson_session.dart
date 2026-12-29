import 'lesson_question.dart';

enum LessonSessionPhase { firstPass, corrections, complete }

class LessonSession {
  LessonSession({
    required this.lessonId,
    required this.sessionId,
    required List<LessonQuestion> questions,
    Map<String, String?> drafts = const {},
    Map<String, LessonQuestionProgress> progress = const {},
    List<String> correctionQueue = const [],
    this.position = 0,
    this.phase = LessonSessionPhase.firstPass,
    this.result,
  }) : questions = List.unmodifiable(questions),
       drafts = Map.unmodifiable(drafts),
       progress = Map.unmodifiable(progress),
       correctionQueue = List.unmodifiable(correctionQueue) {
    if (questions.map((question) => question.id).toSet().length !=
        questions.length) {
      throw ArgumentError('Question ids must be unique within a lesson.');
    }
  }

  final String lessonId;
  final String sessionId;
  final List<LessonQuestion> questions;
  final Map<String, String?> drafts;
  final Map<String, LessonQuestionProgress> progress;
  final List<String> correctionQueue;
  final int position;
  final LessonSessionPhase phase;
  final LessonResult? result;

  LessonQuestion? get currentQuestion {
    if (phase == LessonSessionPhase.firstPass) {
      return position >= 0 && position < questions.length
          ? questions[position]
          : null;
    }
    if (phase == LessonSessionPhase.corrections && correctionQueue.isNotEmpty) {
      return questions
          .where((question) => question.id == correctionQueue.first)
          .firstOrNull;
    }
    return null;
  }

  String? draftFor(String questionId) => drafts[questionId];

  LessonSession setDraft(String questionId, String? value) =>
      _copy(drafts: {...drafts, questionId: value});

  LessonSession recordFirstAttempt(
    String questionId,
    LessonAttemptOutcome outcome, {
    String? answer,
  }) {
    if (phase != LessonSessionPhase.firstPass ||
        progress.containsKey(questionId)) {
      return this;
    }
    final question = questions
        .where((item) => item.id == questionId)
        .firstOrNull;
    if (question == null) throw ArgumentError.value(questionId, 'questionId');
    final updated = {
      ...progress,
      questionId: LessonQuestionProgress(
        questionId: questionId,
        attempts: [LessonQuestionAttempt(outcome: outcome, answer: answer)],
      ),
    };
    final queue = [...correctionQueue];
    if (outcome == LessonAttemptOutcome.incorrect ||
        outcome == LessonAttemptOutcome.almost) {
      if (!queue.contains(questionId)) queue.add(questionId);
    }
    return _copy(progress: updated, correctionQueue: queue);
  }

  LessonSession advanceFirstPass() {
    if (phase != LessonSessionPhase.firstPass) return this;
    if (position + 1 < questions.length) return _copy(position: position + 1);
    if (correctionQueue.isNotEmpty) {
      return _copy(phase: LessonSessionPhase.corrections, position: 0);
    }
    return _copy(phase: LessonSessionPhase.complete);
  }

  LessonSession resolveAlmost(
    String questionId, {
    required bool resolved,
    String? answer,
  }) {
    final existing = progress[questionId];
    if (existing == null ||
        existing.firstAttempt?.outcome != LessonAttemptOutcome.almost ||
        existing.attempts.length > 1) {
      return this;
    }
    final updated = {
      ...progress,
      questionId: LessonQuestionProgress(
        questionId: questionId,
        attempts: [
          ...existing.attempts,
          LessonQuestionAttempt(
            outcome: resolved
                ? LessonAttemptOutcome.correct
                : LessonAttemptOutcome.incorrect,
            answer: answer,
            isCorrection: true,
          ),
        ],
      ),
    };
    final queue = [...correctionQueue];
    if (resolved) {
      queue.remove(questionId);
    } else if (!queue.contains(questionId)) {
      queue.add(questionId);
    }
    return _copy(
      progress: updated,
      correctionQueue: queue,
      phase: phase == LessonSessionPhase.corrections && queue.isEmpty
          ? LessonSessionPhase.complete
          : phase,
    );
  }

  LessonSession resolveCorrection(
    String questionId, {
    required bool correct,
    bool listeningEligible = true,
    String? answer,
  }) {
    if (phase != LessonSessionPhase.corrections ||
        correctionQueue.isEmpty ||
        correctionQueue.first != questionId) {
      return this;
    }
    final existing = progress[questionId];
    if (existing == null) return this;
    final attempts = [
      ...existing.attempts,
      LessonQuestionAttempt(
        outcome: listeningEligible
            ? (correct
                  ? LessonAttemptOutcome.correct
                  : LessonAttemptOutcome.incorrect)
            : LessonAttemptOutcome.skipped,
        answer: answer,
        isCorrection: true,
      ),
    ];
    final queue = [...correctionQueue];
    if (correct || !listeningEligible) {
      queue.removeAt(0);
    }
    final updated = {
      ...progress,
      questionId: LessonQuestionProgress(
        questionId: questionId,
        attempts: attempts,
      ),
    };
    return _copy(
      progress: updated,
      correctionQueue: queue,
      phase: queue.isEmpty ? LessonSessionPhase.complete : phase,
    );
  }

  LessonSession skipListening(String questionId) {
    final question = questions
        .where((item) => item.id == questionId)
        .firstOrNull;
    if (question?.type != LessonQuestionType.listening) return this;
    if (phase == LessonSessionPhase.firstPass) {
      final skipped = recordFirstAttempt(
        questionId,
        LessonAttemptOutcome.skipped,
      );
      return skipped.advanceFirstPass();
    }
    return resolveCorrection(
      questionId,
      correct: false,
      listeningEligible: false,
    );
  }

  LessonSession complete({required int xp}) {
    if (phase == LessonSessionPhase.complete && result != null) return this;
    if (phase != LessonSessionPhase.complete) return this;
    final first = progress.values
        .map((item) => item.firstAttempt)
        .whereType<LessonQuestionAttempt>();
    final scored = first
        .where((attempt) => attempt.outcome != LessonAttemptOutcome.skipped)
        .toList();
    final correct = scored
        .where((attempt) => attempt.outcome == LessonAttemptOutcome.correct)
        .length;
    final skipped = first
        .where((attempt) => attempt.outcome == LessonAttemptOutcome.skipped)
        .length;
    final accuracy = scored.isEmpty ? 0.0 : correct / scored.length;
    final resolvedXp = scored.isEmpty
        ? 0
        : (20 * accuracy).round().clamp(5, 20).toInt();
    return _copy(
      result: LessonResult(
        lessonId: lessonId,
        sessionId: sessionId,
        eligibleScoredCount: scored.length,
        firstTryCorrectCount: correct,
        skippedCount: skipped,
        xp: resolvedXp,
      ),
    );
  }

  LessonSession _copy({
    Map<String, String?>? drafts,
    Map<String, LessonQuestionProgress>? progress,
    List<String>? correctionQueue,
    int? position,
    LessonSessionPhase? phase,
    LessonResult? result,
  }) => LessonSession(
    lessonId: lessonId,
    sessionId: sessionId,
    questions: questions,
    drafts: drafts ?? this.drafts,
    progress: progress ?? this.progress,
    correctionQueue: correctionQueue ?? this.correctionQueue,
    position: position ?? this.position,
    phase: phase ?? this.phase,
    result: result ?? this.result,
  );
}
