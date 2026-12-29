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
    this.feedback,
    this.teachingDetails = false,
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
  final LessonAttemptOutcome? feedback;
  final bool teachingDetails;

  bool get hasProgress =>
      position > 0 ||
      teachingDetails ||
      progress.isNotEmpty ||
      drafts.values.any((value) => value?.trim().isNotEmpty == true);

  LessonSession showDetails() => _copy(teachingDetails: true);
  LessonSession showFeedback(LessonAttemptOutcome value) =>
      _copy(feedback: value);
  LessonSession dismissFeedback() => _copy(clearFeedback: true);

  int get correctionTotal => progress.values
      .where(
        (p) =>
            p.firstAttempt?.outcome == LessonAttemptOutcome.incorrect ||
            (p.firstAttempt?.outcome == LessonAttemptOutcome.almost &&
                p.attempts.length > 1 &&
                p.attempts[1].outcome == LessonAttemptOutcome.incorrect),
      )
      .length;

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
    if (outcome == LessonAttemptOutcome.incorrect) {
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
    final missed = <String>{};
    var correct = 0;
    var skipped = 0;
    for (final q in questions) {
      final p = progress[q.id];
      if (p == null || !p.hasFirstAttempt || !q.scored) continue;
      if (p.attempts.any((a) => a.outcome == LessonAttemptOutcome.skipped)) {
        skipped++;
      } else {
        if (p.firstAttempt!.outcome == LessonAttemptOutcome.correct) {
          correct++;
        } else {
          missed.add(q.id);
        }
      }
    }
    final scored = correct + missed.length;
    return _copy(
      result: LessonResult(
        lessonId: lessonId,
        sessionId: sessionId,
        eligibleScoredCount: scored,
        missedQuestionIds: Set.unmodifiable(missed),
        firstTryCorrectCount: correct,
        skippedCount: skipped,
        xp: scored == 0 ? 0 : xp,
      ),
    );
  }

  LessonSession _copy({
    Map<String, String?>? drafts,
    Map<String, LessonQuestionProgress>? progress,
    List<String>? correctionQueue,
    int? position,
    LessonSessionPhase? phase,
    LessonAttemptOutcome? feedback,
    bool clearFeedback = false,
    bool? teachingDetails,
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
    feedback: clearFeedback ? null : feedback ?? this.feedback,
    teachingDetails: teachingDetails ?? this.teachingDetails,
    result: result ?? this.result,
  );
}
