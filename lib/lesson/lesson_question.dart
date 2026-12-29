class LessonText {
  const LessonText({required this.de, required this.en});

  final String de;
  final String en;
  String forLanguage(String language) => language == 'de' ? de : en;
}

enum LessonQuestionType { teaching, choice, written, listening, wordBank }

enum ChoiceVariant { reading, article, pictureArticle, pictureNoun }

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
    this.variant = ChoiceVariant.reading,
    this.source,
    this.hint,
    this.image,
    this.nouns = const [],
    this.guided = false,
    this.allowLookup = false,
  }) : choices = List.unmodifiable(choices),
       acceptedAnswers = List.unmodifiable(acceptedAnswers);

  final String id;
  final LessonQuestionType type;
  final LessonText prompt;
  final ChoiceVariant variant;
  final String? source, image;
  final LessonText? hint;
  final List<String> nouns;
  final List<String> choices;
  final List<String> acceptedAnswers;
  final LessonText? explanation;
  final String? audioId;
  final bool guided;
  final bool allowLookup;
  bool get scored => !guided && type != LessonQuestionType.teaching;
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
    required this.missedQuestionIds,
  });

  final String lessonId;
  final String sessionId;
  final int eligibleScoredCount;
  final int firstTryCorrectCount;
  final int skippedCount;
  final int xp;
  final Set<String> missedQuestionIds;

  double? get accuracy => eligibleScoredCount == 0
      ? null
      : firstTryCorrectCount / eligibleScoredCount;
  int? get percentage => accuracy == null ? null : (accuracy! * 100).round();
}

String normalizeAnswer(String value) => value
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[.!?]+$'), '')
    .replaceAll(RegExp(r'\s+'), ' ');

extension LessonAnswer on LessonQuestion {
  bool accepts(String answer) => acceptedAnswers.any(
    (expected) => normalizeAnswer(answer) == normalizeAnswer(expected),
  );

  String? articleCue(String answer) {
    const articles = {
      'der',
      'die',
      'das',
      'ein',
      'eine',
      'einen',
      'einem',
      'einer',
      'den',
      'dem',
    };
    final words = normalizeAnswer(answer).split(' ');
    for (final target in acceptedAnswers) {
      final expected = normalizeAnswer(target).split(' ');
      if (words.length != expected.length) continue;
      final differences = [
        for (var i = 0; i < words.length; i++)
          if (words[i] != expected[i]) i,
      ];
      if (differences.length != 1) continue;
      final i = differences.single;
      if (i + 1 < words.length &&
          articles.contains(words[i]) &&
          articles.contains(expected[i])) {
        return target.split(' ')[i + 1].replaceAll(RegExp(r'[,!.?]'), '');
      }
    }
    return null;
  }

  bool isClose(String answer) {
    if (type != LessonQuestionType.written) return false;
    if (articleCue(answer) != null) return true;
    return acceptedAnswers.any((target) {
      var a = normalizeAnswer(answer);
      var b = normalizeAnswer(target);
      if (a.length > b.length) (a, b) = (b, a);
      if (b.length - a.length > 1 || a == b || a.isEmpty) return false;
      var i = 0;
      while (i < a.length && a[i] == b[i]) {
        i++;
      }
      return a.substring(a.length == b.length ? i + 1 : i) ==
          b.substring(i + 1);
    });
  }
}
