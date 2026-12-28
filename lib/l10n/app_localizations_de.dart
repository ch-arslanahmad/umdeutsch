// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'umDeutsch';

  @override
  String get welcomeHeading => 'Hallo! Lass uns Deutsch lernen.';

  @override
  String get welcomeDescription =>
      'Starte mit A1: kurze Lektionen, Alltagswörter und praktische deutsche Dialoge.';

  @override
  String get welcomeNameLabel => 'Wie sollen wir dich nennen?';

  @override
  String get welcomeNameHint => 'Dein Name';

  @override
  String get welcomeNameHelper => 'Nur ein Name. Kein Konto nötig.';

  @override
  String get welcomeGetStarted => 'Los geht\'s';

  @override
  String get loadingPleaseWait => 'Bitte warten...';

  @override
  String get homePageTitle => 'Dein Deutschkurs';

  @override
  String get navigationHome => 'Startseite';

  @override
  String get navigationHomeTooltip => 'Home';

  @override
  String get navigationPractice => 'Üben';

  @override
  String get navigationPracticeTooltip => 'Practice';

  @override
  String get navigationWords => 'Wörter';

  @override
  String get navigationWordsTooltip => 'Words';

  @override
  String get navigationProfile => 'Profil';

  @override
  String get navigationProfileTooltip => 'Profile';

  @override
  String get germanCourse => 'Deutschkurs';

  @override
  String streakLabel(int count) {
    return '$count Tage in Folge';
  }

  @override
  String get launchTip => 'Lerne den Artikel mit jedem Nomen.';

  @override
  String homeWelcome(String name) {
    return 'Willkommen, $name!';
  }

  @override
  String experiencePoints(int count) {
    return '$count XP';
  }

  @override
  String get genericLearner => 'Lernende';
}
