// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'umDeutsch';

  @override
  String get welcomeHeading => 'Hallo! Let’s learn German.';

  @override
  String get welcomeDescription =>
      'Start from A1 with short lessons, everyday words and practical German dialogues.';

  @override
  String get welcomeNameLabel => 'What should we call you?';

  @override
  String get welcomeNameHint => 'Your name';

  @override
  String get welcomeNameHelper => 'Just a name. No account needed.';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String get loadingPleaseWait => 'Please wait...';

  @override
  String get homeGreeting => 'Hallo! Ready to learn?';

  @override
  String get homeJourneyTitle => 'Your German journey';

  @override
  String get homeCourseProgress => 'Course progress';

  @override
  String homeLessonsProgress(int completed, int total) {
    return '$completed of $total lessons';
  }

  @override
  String get homeLearningPath => 'Your learning path';

  @override
  String homeLessonUpNext(int number) {
    return 'LESSON $number · UP NEXT';
  }

  @override
  String homeLessonInProgress(int number) {
    return 'LESSON $number · IN PROGRESS';
  }

  @override
  String get homeStartLesson => 'Start lesson';

  @override
  String get homeResumeLesson => 'Continue lesson';

  @override
  String homeLessonCompleted(int number) {
    return 'Lesson $number · Complete';
  }

  @override
  String homeLessonLocked(int number) {
    return 'Lesson $number · Locked';
  }

  @override
  String get homeReplayLesson => 'Replay lesson';

  @override
  String get homeCourseComplete =>
      'Keep your new German fresh with a short review.';

  @override
  String get homeCourseCompleteTitle => 'You finished your first unit!';

  @override
  String get homePractice => 'Start practice';

  @override
  String get homeOfflineTitle => 'No internet connection';

  @override
  String get homeOfflineDescription => 'Reconnect and try again.';

  @override
  String get homeRetry => 'Retry';

  @override
  String get homeLocalDataTitle => 'Couldn’t load lessons';

  @override
  String get homeLocalDataDescription => 'Try loading your saved course again.';

  @override
  String get progressUnavailable => 'Progress unavailable';

  @override
  String get homeLessonHelloTitle => 'Hello!';

  @override
  String get homeLessonHelloGoal => 'Greet someone in German.';

  @override
  String get homeLessonIntroduceTitle => 'Introduce yourself';

  @override
  String get homeLessonIntroduceGoal => 'Say your name and ask someone theirs.';

  @override
  String get homeLessonCafeTitle => 'At a café';

  @override
  String get homeLessonCafeGoal => 'Order a drink politely in German.';

  @override
  String get homeLessonShoppingTitle => 'Shopping';

  @override
  String get homeLessonShoppingGoal => 'Shop for everyday items in German.';

  @override
  String get homeLessonDirectionsTitle => 'Finding your way';

  @override
  String get homeLessonDirectionsGoal =>
      'Ask for directions and understand the answer.';

  @override
  String get homePageTitle => 'Your German course';

  @override
  String get navigationHome => 'Home';

  @override
  String get navigationHomeTooltip => 'Startseite';

  @override
  String get navigationPractice => 'Practice';

  @override
  String get navigationPracticeTooltip => 'Üben';

  @override
  String get navigationWords => 'Words';

  @override
  String get navigationWordsTooltip => 'Wörter';

  @override
  String get navigationProfile => 'Profile';

  @override
  String get navigationProfileTooltip => 'Profil';

  @override
  String get germanCourse => 'German course';

  @override
  String streakLabel(int count) {
    return '$count day streak';
  }

  @override
  String streakTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get streakCurrent => 'Current streak';

  @override
  String streakDuration(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get streakStart => 'Start your streak';

  @override
  String get streakThreeDayDescription => 'You practised three days in a row.';

  @override
  String streakDescription(Object count) {
    return 'You practised $count days in a row.';
  }

  @override
  String get streakStartDescription =>
      'Complete an exercise in a lesson or Practice to earn your first day.';

  @override
  String get streakFirstDescription =>
      'Your first day counts. Come back tomorrow to make it two.';

  @override
  String get streakThisWeek => 'This week';

  @override
  String get streakDone => 'Done';

  @override
  String get streakMissed => 'Missed';

  @override
  String get streakLater => 'Later';

  @override
  String get streakToday => 'Today';

  @override
  String get streakLoading => 'Loading activity';

  @override
  String get dataWordsLearned => 'Words learned';

  @override
  String get lessonFeedbackCorrectTitle => 'Correct!';

  @override
  String get lessonFeedbackIncorrectTitle => 'Not quite';

  @override
  String get lessonFeedbackAlmostTitle => 'Almost';

  @override
  String get lessonVocabGrammarTitle => 'Useful words and grammar';

  @override
  String get lessonReadDialogue => 'Read the dialogue.';

  @override
  String get lessonChooseAnswer => 'Choose one answer.';

  @override
  String get launchTip => 'Learn the article with every noun.';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String experiencePoints(int count) {
    return '$count XP';
  }

  @override
  String get genericLearner => 'Learner';

  @override
  String get lessonLeaveTitle => 'Leave this lesson?';

  @override
  String get lessonLeaveBody =>
      'Your place is saved. You can pick up where you left off.';

  @override
  String get lessonKeep => 'Keep learning';

  @override
  String get lessonLeave => 'Leave lesson';

  @override
  String get lessonLoading => 'Getting your lesson ready';

  @override
  String get lessonLearn => 'Learn';

  @override
  String get lessonLoadError => 'Couldn’t load the lesson';

  @override
  String get lessonLoadRetry => 'Try opening the lesson again.';

  @override
  String get lessonSaveError => 'Couldn’t save your progress';

  @override
  String get lessonSaveRetry => 'Try again before leaving this lesson.';

  @override
  String lessonSkipped(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listening tasks were skipped and not scored.',
      one: 'One listening task was skipped and not scored.',
    );
    return '$_temp0';
  }

  @override
  String get lessonRepaired =>
      'All missed answers corrected. Keep practising to build confidence.';

  @override
  String get lessonProgress => 'Lesson progress';

  @override
  String get lessonFix => 'Fix mistakes';

  @override
  String get lessonAssess => 'Start assessment';

  @override
  String get lessonDialogue => 'Dialogue';

  @override
  String get lessonWordMeaning => 'Word meaning';

  @override
  String get lessonEnglish => 'English';

  @override
  String get lessonArticle => 'Article';

  @override
  String get lessonNoun => 'Word';

  @override
  String get lessonChooseBoth => 'Choose the article and the word.';

  @override
  String lessonArticleHint(Object noun) {
    return 'Check the article before $noun.';
  }

  @override
  String get lessonSpellingHint =>
      'Check the spelling. One letter may be missing or different.';

  @override
  String get lessonStopAudio => 'Stop audio';

  @override
  String get lessonImmersionCount => '3 LEKTIONEN ABGESCHLOSSEN';

  @override
  String get lessonImmersionTitle => 'Jetzt auf Deutsch!';

  @override
  String get lessonImmersionBody =>
      'Your app is now in German so you can practise as you go.';

  @override
  String get lessonImmersionPath =>
      'Change back anytime: tap the mascot, then follow the language path.';

  @override
  String get lessonImmersionSteps => 'Profil › Einstellungen › Sprache';

  @override
  String get lessonImmersionContinue => 'Weiter auf Deutsch';

  @override
  String get lessonClose => 'Close lesson';

  @override
  String get lessonContinue => 'Continue';

  @override
  String get lessonCheck => 'Check answer';

  @override
  String get lessonDone => 'Done';

  @override
  String get lessonExerciseLabel => 'Your turn';

  @override
  String get lessonReadingLabel => 'A short story';

  @override
  String get lessonGrammarLabel => 'Grammar tip';

  @override
  String get lessonCorrection => 'Review';

  @override
  String get lessonCorrectionHint => 'Let’s practice that one again.';

  @override
  String get lessonGreeting => 'Guten Tag';

  @override
  String get lessonGreetingTeaching =>
      'Use “Guten Tag” to greet someone during the day. It is a polite, everyday phrase.';

  @override
  String get lessonGreetingMeaning => 'Good day / Hello';

  @override
  String get lessonFormalQuestion => 'Wie geht es Ihnen?';

  @override
  String get lessonFormalTeaching =>
      '“Wie geht es Ihnen?” is a polite way to ask “How are you?” Use “Ihnen” when speaking formally.';

  @override
  String get lessonChoicePrompt => 'Which phrase means “Good day / Hello”?';

  @override
  String get lessonChoiceGoodMorning => 'Guten Morgen';

  @override
  String get lessonChoiceGoodNight => 'Gute Nacht';

  @override
  String get lessonWrittenPrompt => 'Write “How are you?” in formal German.';

  @override
  String get lessonWrittenHint => 'Type your answer in German';

  @override
  String get lessonYourAnswer => 'Your answer';

  @override
  String get lessonListeningPrompt =>
      'Listen and choose the greeting you hear.';

  @override
  String get lessonListeningOrder => 'Listen to the order';

  @override
  String get lessonTapLabel => 'Tap';

  @override
  String get lessonWordBankPrompt =>
      'Build the formal question: “How are you?”';

  @override
  String get lessonWordWie => 'Wie';

  @override
  String get lessonWordGeht => 'geht';

  @override
  String get lessonWordEs => 'es';

  @override
  String get lessonWordIhnen => 'Ihnen?';

  @override
  String get lessonWordBankAnswer => 'Wie geht es Ihnen?';

  @override
  String get lessonYourSentence => 'Your sentence';

  @override
  String get lessonWordBankLabel => 'Word bank';

  @override
  String get lessonWordBankEmpty => 'Tap words to build your answer';

  @override
  String get lessonWordBankClear => 'Clear sentence';

  @override
  String get lessonReplayAudio => 'Play audio';

  @override
  String get lessonCantListen => 'Can’t listen now';

  @override
  String get lessonCorrect => 'That’s right!';

  @override
  String get lessonAlmost => 'Almost there';

  @override
  String get lessonAlmostHint => 'Try once more — you’re close.';

  @override
  String get lessonNotQuite => 'Not quite. We’ll review this at the end.';

  @override
  String get lessonTryAgain => 'Try again';

  @override
  String get lessonCorrectAnswer => 'Correct answer';

  @override
  String get lessonFirstTryScore => 'First-try score';

  @override
  String get lessonXpEarnedLabel => 'XP earned';

  @override
  String get lessonCompleteTitle => 'Lesson complete!';

  @override
  String get lessonResultMessage => 'Great work. Keep building your German.';

  @override
  String get lessonResultXpDetail => 'This lesson';

  @override
  String lessonResultScoreDetail(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String lessonXpEarned(int count) {
    return '+$count XP';
  }
}
