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
  String get homeGreeting => 'Hallo! Bereit zu lernen?';

  @override
  String get homeJourneyTitle => 'Deine Deutschreise';

  @override
  String get homeCourseProgress => 'Kursfortschritt';

  @override
  String homeLessonsProgress(int completed, int total) {
    return '$completed von $total Lektionen';
  }

  @override
  String get homeLearningPath => 'Dein Lernweg';

  @override
  String homeLessonUpNext(int number) {
    return 'LEKTION $number · ALS NÄCHSTES';
  }

  @override
  String homeLessonInProgress(int number) {
    return 'LEKTION $number · IN BEARBEITUNG';
  }

  @override
  String get homeStartLesson => 'Lektion starten';

  @override
  String get homeResumeLesson => 'Lektion fortsetzen';

  @override
  String homeLessonCompleted(int number) {
    return 'Lektion $number · Abgeschlossen';
  }

  @override
  String homeLessonLocked(int number) {
    return 'Lektion $number · Gesperrt';
  }

  @override
  String get homeReplayLesson => 'Lektion wiederholen';

  @override
  String get homeCourseComplete =>
      'Du hast den Starterkurs abgeschlossen. Übe weiter, damit du das Gelernte behältst.';

  @override
  String get homeCourseCompleteTitle => 'Starterkurs abgeschlossen!';

  @override
  String get homePractice => 'Jetzt üben';

  @override
  String get homeOfflineTitle => 'Du bist offline';

  @override
  String get homeOfflineDescription =>
      'Für die Startseite brauchst du eine Internetverbindung. Verbinde dich und versuche es erneut.';

  @override
  String get homeRetry => 'Erneut versuchen';

  @override
  String get homeLocalDataTitle =>
      'Dein Fortschritt konnte nicht geladen werden';

  @override
  String get homeLocalDataDescription =>
      'Deine gespeicherten Kursdaten sind gerade nicht verfügbar. Versuche es erneut, um die Startseite wiederherzustellen.';

  @override
  String get homeLessonHelloTitle => 'Hallo!';

  @override
  String get homeLessonHelloGoal => 'Jemanden auf Deutsch begrüßen.';

  @override
  String get homeLessonIntroduceTitle => 'Dich vorstellen';

  @override
  String get homeLessonIntroduceGoal =>
      'Deinen Namen sagen und nach dem Namen fragen.';

  @override
  String get homeLessonCafeTitle => 'Im Café';

  @override
  String get homeLessonCafeGoal => 'Höflich ein Getränk auf Deutsch bestellen.';

  @override
  String get homeLessonShoppingTitle => 'Einkaufen';

  @override
  String get homeLessonShoppingGoal =>
      'Alltagsgegenstände auf Deutsch einkaufen.';

  @override
  String get homeLessonDirectionsTitle => 'Den Weg finden';

  @override
  String get homeLessonDirectionsGoal =>
      'Nach dem Weg fragen und die Antwort verstehen.';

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
