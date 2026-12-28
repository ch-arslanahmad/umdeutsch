enum LessonQuestionType { teaching, choice, written, listening, wordBank }

enum LessonAttemptOutcome { correct, incorrect, almost, skipped }

class LessonQuestion {
  LessonQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    List<String> choices = const [],
    List<String> acceptedAnswers = const [],
    this.explanation,
    this.audioId,
  }) : choices = List.unmodifiable(choices),
       acceptedAnswers = List.unmodifiable(acceptedAnswers);

  final String id;
  final LessonQuestionType type;
  final String prompt;
  final List<String> choices;
  final List<String> acceptedAnswers;
  final String? explanation;
  final String? audioId;
}

class LessonQuestionAttempt {
  const LessonQuestionAttempt({
    required this.outcome,
    required this.answer,
    this.isCorrection = false,
  });

  final LessonAttemptOutcome outcome;
  final String? answer;
  final bool isCorrection;
}

class LessonQuestionProgress {
  LessonQuestionProgress({
    required this.questionId,
    List<LessonQuestionAttempt> attempts = const [],
  }) : attempts = List.unmodifiable(attempts);

  final String questionId;
  final List<LessonQuestionAttempt> attempts;

  bool get hasFirstAttempt => attempts.isNotEmpty;
  LessonQuestionAttempt? get firstAttempt =>
      hasFirstAttempt ? attempts.first : null;
}

class LessonResult {
  const LessonResult({
    required this.lessonId,
    required this.sessionId,
    required this.eligibleScoredCount,
    required this.firstTryCorrectCount,
    required this.skippedCount,
    required this.xp,
  });

  final String lessonId;
  final String sessionId;
  final int eligibleScoredCount;
  final int firstTryCorrectCount;
  final int skippedCount;
  final int xp;

  double? get accuracy => eligibleScoredCount == 0
      ? null
      : firstTryCorrectCount / eligibleScoredCount;
  int? get percentage => accuracy == null ? null : (accuracy! * 100).round();
}
