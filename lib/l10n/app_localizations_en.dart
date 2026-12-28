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
