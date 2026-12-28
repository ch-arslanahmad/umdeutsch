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
  String get launchTip => 'Learn the article with every noun.';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get genericLearner => 'Learner';
}
