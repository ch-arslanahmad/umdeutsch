import 'lesson_catalog.dart';
import 'lesson_question.dart';

enum PracticeActivity {
  mixed,
  missed,
  vocabulary,
  readGerman,
  readEnglish,
  writeGerman,
}

/// Only questions from completed lessons enter a practice round. Generated
/// review variants have deterministic IDs so missed ones can be reviewed later.
abstract final class PracticeCatalog {
  static List<LessonQuestion> questionsFor(
    PracticeActivity activity,
    Set<String> completedLessonIds,
    Set<String> missedQuestionIds, {
    DateTime? today,
  }) {
    final learned = LessonCatalog.lessons.reversed
        .where((lesson) => completedLessonIds.contains(lesson.id))
        .toList();
    if (learned.isEmpty) return const [];
    // Rotate short rounds across all learned material with no extra stored
    // counters. Both word-bank directions remain available at every level.
    final date = today ?? DateTime.now();
    final day = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(1970)).inDays;
    final rotating = learned[day % learned.length];
    switch (activity) {
      case PracticeActivity.mixed:
        return [
          _reading(rotating, germanSource: true),
          ..._typeQuestions(
            learned[(day + 1) % learned.length],
            LessonQuestionType.written,
          ).take(1),
          ..._typeQuestions(
            learned[(day + 2) % learned.length],
            LessonQuestionType.listening,
          ).take(1),
          _bank(rotating, germanToEnglish: day.isEven),
        ];
      case PracticeActivity.missed:
        final candidates = <String, LessonQuestion>{
          for (final lesson in learned)
            for (final question in [
              for (final q in lesson.questions)
                if (q.scored) _withSource(lesson, q),
              _reading(lesson, germanSource: true),
              _reading(lesson, germanSource: false),
              _bank(lesson, germanToEnglish: true),
              _bank(lesson, germanToEnglish: false),
              ..._vocabulary(lesson),
            ])
              question.id: question,
        };
        return [
          for (final id in missedQuestionIds)
            if (candidates.containsKey(id)) candidates[id]!,
        ];
      case PracticeActivity.vocabulary:
        return _vocabulary(rotating);
      case PracticeActivity.readGerman:
        return [_reading(rotating, germanSource: true)];
      case PracticeActivity.readEnglish:
        return [_reading(rotating, germanSource: false)];
      case PracticeActivity.writeGerman:
        return _typeQuestions(
          rotating,
          LessonQuestionType.written,
        ).take(1).toList();
    }
  }

  static List<LessonQuestion> _typeQuestions(
    LessonContent lesson,
    LessonQuestionType type,
  ) => [
    for (final question in lesson.questions)
      if (question.scored && question.type == type)
        _withSource(lesson, question),
  ];

  // The shared player normally takes its dialogue from the lesson. Carry the
  // same exact source here, since a missed round may span multiple lessons.
  static LessonQuestion _withSource(LessonContent lesson, LessonQuestion q) =>
      LessonQuestion(
        id: q.id,
        type: q.type,
        prompt: q.prompt,
        choices: q.choices,
        acceptedAnswers: q.acceptedAnswers,
        explanation: q.explanation,
        audioId: q.audioId,
        variant: q.variant,
        hint: q.hint,
        image: q.image,
        nouns: q.nouns,
        allowLookup: q.allowLookup,
        source:
            q.source ??
            (q.type == LessonQuestionType.choice
                ? lesson.dialogue.map((line) => line.text.de).join(' ')
                : null),
      );

  // Bilingual comprehension uses the actual article introduced in each lesson.
  // Questions and answer direction are deliberately independent of UI locale.
  static LessonQuestion _reading(
    LessonContent lesson, {
    required bool germanSource,
  }) {
    final (
      promptEn,
      promptDe,
      answersEn,
      answersDe,
      answerIndex,
    ) = switch (lesson.id) {
      'hello' => (
        'How does Mia say goodbye?',
        'Wie verabschiedet sich Mia?',
        ['Good day!', 'Bye!'],
        ['Guten Tag!', 'Tschüss!'],
        1,
      ),
      'introduce-yourself' => (
        'What is the new person’s name?',
        'Wie heißt die neue Person?',
        ['Sam', 'Lea'],
        ['Sam', 'Lea'],
        1,
      ),
      'cafe' => (
        'What does Nora ask for first?',
        'Was bestellt Nora zuerst?',
        ['A coffee.', 'A tea.'],
        ['Einen Kaffee.', 'Einen Tee.'],
        0,
      ),
      'shopping' => (
        'How much is the scarf?',
        'Wie viel kostet der Schal?',
        ['Ten euros.', 'Twenty euros.'],
        ['Zehn Euro.', 'Zwanzig Euro.'],
        1,
      ),
      _ => (
        'Where should Lina go first?',
        'Wohin soll Lina zuerst gehen?',
        ['Straight ahead.', 'To the right.'],
        ['Geradeaus.', 'Nach rechts.'],
        0,
      ),
    };
    final prompt = germanSource ? promptEn : promptDe;
    final answers = germanSource ? answersEn : answersDe;
    return LessonQuestion(
      id: 'practice-${lesson.id}-read-${germanSource ? 'de' : 'en'}',
      type: LessonQuestionType.choice,
      prompt: LessonText(en: prompt, de: prompt),
      source: germanSource ? lesson.article.de : lesson.article.en,
      choices: answers,
      acceptedAnswers: [answers[answerIndex]],
      // Assistance in a German passage is deliberate; never translate the
      // English source as though its tokens were German.
      allowLookup: germanSource,
    );
  }

  static LessonQuestion _bank(
    LessonContent lesson, {
    required bool germanToEnglish,
  }) {
    // Use an already-taught complete sentence with its authentic translation.
    // The dialogue's first utterance exists in every current completed lesson.
    final sentence = lesson.dialogue.first.text;
    final source = germanToEnglish ? sentence.de : sentence.en;
    final answer = germanToEnglish ? sentence.en : sentence.de;
    return LessonQuestion(
      id: 'practice-${lesson.id}-bank-${germanToEnglish ? 'en' : 'de'}',
      type: LessonQuestionType.wordBank,
      prompt: germanToEnglish
          ? const LessonText(
              en: 'Translate into English',
              de: 'Übersetze ins Englische',
            )
          : const LessonText(
              en: 'Translate into German',
              de: 'Übersetze ins Deutsche',
            ),
      source: source,
      choices: answer.split(RegExp(r'\s+')),
      acceptedAnswers: [answer],
    );
  }

  static List<LessonQuestion> _vocabulary(LessonContent lesson) {
    // The apple and its article are taught explicitly in Shopping, using the
    // exact bundled OpenMoji illustration used by the guided lesson.
    if (lesson.id == 'shopping') {
      return [
        for (final q in lesson.questions)
          if (q.guided && q.variant != ChoiceVariant.reading)
            LessonQuestion(
              id: 'practice-${q.id}',
              type: q.type,
              prompt: q.prompt,
              choices: q.choices,
              acceptedAnswers: q.acceptedAnswers,
              variant: q.variant,
              source: q.source,
              image: q.image,
              nouns: q.nouns,
            ),
      ];
    }

    final words = lesson.vocabulary;
    final nouns = words.where((word) => word.article != null).toList();
    if (nouns.length >= 2) {
      final word = nouns.first;
      final image = word.id == 'kaffee'
          ? 'assets/illustrations/openmoji/hot-beverage-2615.svg'
          : null;
      return [
        LessonQuestion(
          id: 'practice-${word.id}-article',
          type: LessonQuestionType.choice,
          variant: ChoiceVariant.pictureArticle,
          prompt: const LessonText(
            en: 'Tap the correct article',
            de: 'Wähle den richtigen Artikel',
          ),
          source: '___ ${word.german}',
          image: image,
          choices: const ['der', 'die', 'das'],
          acceptedAnswers: [word.article!],
        ),
        LessonQuestion(
          id: 'practice-${word.id}-noun',
          type: LessonQuestionType.choice,
          variant: ChoiceVariant.pictureNoun,
          prompt: const LessonText(
            en: 'What is this in German?',
            de: 'Wie heißt das auf Deutsch?',
          ),
          source: word.english,
          image: image,
          choices: const ['der', 'die', 'das'],
          nouns: [for (final item in nouns.reversed) item.german],
          acceptedAnswers: [word.displayWord],
        ),
      ];
    }

    // Early greeting lessons do not contain pictured nouns. Review learned
    // phrases now, rather than inventing articles or unlocking later words.
    return [
      for (final word in words.take(2))
        LessonQuestion(
          id: 'practice-${word.id}-meaning',
          type: LessonQuestionType.choice,
          prompt: const LessonText(
            en: 'Translate into German',
            de: 'Übersetze ins Deutsche',
          ),
          source: word.english,
          choices: [
            word.displayWord,
            for (final distractor
                in words.where((w) => w.id != word.id).take(2))
              distractor.displayWord,
          ]..sort(),
          acceptedAnswers: [word.displayWord],
        ),
    ];
  }
}
