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
  String get launchTip => 'Lerne den Artikel mit jedem Nomen.';

  @override
  String homeWelcome(String name) {
    return 'Willkommen, $name!';
  }

  @override
  String get genericLearner => 'Lernende';
}
