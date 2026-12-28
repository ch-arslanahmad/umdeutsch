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
      'You completed the starter course. Keep practicing to retain what you learned.';

  @override
  String get homeCourseCompleteTitle => 'Starter course complete!';

  @override
  String get homePractice => 'Go to Practice';

  @override
  String get homeOfflineTitle => 'You’re offline';

  @override
  String get homeOfflineDescription =>
      'Home needs an internet connection. Reconnect and try again.';

  @override
  String get homeRetry => 'Retry';

  @override
  String get homeLocalDataTitle => 'Couldn’t load your progress';

  @override
  String get homeLocalDataDescription =>
      'Your saved course data is unavailable right now. Try again to restore your Home screen.';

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
}
