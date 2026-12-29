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
      'Festige dein Deutsch mit einer kurzen Wiederholung.';

  @override
  String get homeCourseCompleteTitle => 'Erste Einheit geschafft!';

  @override
  String get homePractice => 'Jetzt üben';

  @override
  String get homeOfflineTitle => 'Keine Internetverbindung';

  @override
  String get homeOfflineDescription =>
      'Stelle eine Internetverbindung her und versuche es erneut.';

  @override
  String get homeRetry => 'Erneut versuchen';

  @override
  String get homeLocalDataTitle => 'Lektionen konnten nicht geladen werden';

  @override
  String get homeLocalDataDescription =>
      'Versuche, deinen gespeicherten Kurs erneut zu laden.';

  @override
  String get progressUnavailable => 'Fortschritt nicht verfügbar';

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
  String streakTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get streakCurrent => 'Aktuelle Serie';

  @override
  String streakDuration(num count) {
    return '$count Tage';
  }

  @override
  String get streakStart => 'Starte deine Serie';

  @override
  String get streakThreeDayDescription => 'Du hast drei Tage in Folge geübt.';

  @override
  String streakDescription(Object count) {
    return 'Du hast $count Tage in Folge geübt.';
  }

  @override
  String get streakStartDescription =>
      'Schließe eine Aufgabe in einer Lektion oder im Übungsbereich ab, um deine Serie zu starten.';

  @override
  String get streakFirstDescription =>
      'Dein erster Tag zählt. Komm morgen wieder, dann sind es zwei.';

  @override
  String get streakThisWeek => 'Diese Woche';

  @override
  String get streakDone => 'Fertig';

  @override
  String get streakMissed => 'Fehlt';

  @override
  String get streakLater => 'Später';

  @override
  String get streakToday => 'Heute';

  @override
  String get streakLoading => 'Aktivität wird geladen';

  @override
  String get dataWordsLearned => 'Gelernte Wörter';

  @override
  String get lessonFeedbackCorrectTitle => 'Richtig!';

  @override
  String get lessonFeedbackIncorrectTitle => 'Noch nicht ganz';

  @override
  String get lessonFeedbackAlmostTitle => 'Fast';

  @override
  String get lessonVocabGrammarTitle => 'Nützliche Wörter und Grammatik';

  @override
  String get lessonReadDialogue => 'Lies den Dialog.';

  @override
  String get lessonChooseAnswer => 'Wähle eine Antwort.';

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

  @override
  String get lessonLeaveTitle => 'Lektion verlassen?';

  @override
  String get lessonLeaveBody =>
      'Dein Fortschritt wird gespeichert. Du kannst hier weitermachen.';

  @override
  String get lessonKeep => 'Weiterlernen';

  @override
  String get lessonLeave => 'Lektion verlassen';

  @override
  String get lessonLoading => 'Deine Lektion wird vorbereitet';

  @override
  String get lessonLearn => 'Lernen';

  @override
  String get lessonLoadError => 'Lektion konnte nicht geladen werden';

  @override
  String get lessonLoadRetry => 'Öffne die Lektion erneut.';

  @override
  String get lessonSaveError => 'Fortschritt konnte nicht gespeichert werden';

  @override
  String get lessonSaveRetry =>
      'Versuche es erneut, bevor du die Lektion verlässt.';

  @override
  String lessonSkipped(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Höraufgaben wurden übersprungen und nicht gewertet.',
      one: 'Eine Höraufgabe wurde übersprungen und nicht gewertet.',
    );
    return '$_temp0';
  }

  @override
  String get lessonRepaired =>
      'Alle Fehler korrigiert. Übe weiter, um sicherer zu werden.';

  @override
  String get lessonProgress => 'Lektionsfortschritt';

  @override
  String get lessonFix => 'Fehler korrigieren';

  @override
  String get lessonAssess => 'Aufgaben starten';

  @override
  String get lessonDialogue => 'Dialog';

  @override
  String get lessonWordMeaning => 'Wortbedeutung';

  @override
  String get lessonEnglish => 'Englisch';

  @override
  String get lessonArticle => 'Artikel';

  @override
  String get lessonNoun => 'Wort';

  @override
  String get lessonChooseBoth => 'Wähle den Artikel und das Wort.';

  @override
  String lessonArticleHint(Object noun) {
    return 'Prüfe den Artikel vor „$noun“.';
  }

  @override
  String get lessonSpellingHint =>
      'Prüfe die Schreibweise. Ein Buchstabe fehlt oder ist anders.';

  @override
  String get lessonStopAudio => 'Wiedergabe stoppen';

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
  String get lessonClose => 'Lektion schließen';

  @override
  String get lessonContinue => 'Weiter';

  @override
  String get lessonCheck => 'Antwort prüfen';

  @override
  String get lessonDone => 'Fertig';

  @override
  String get lessonExerciseLabel => 'Du bist dran';

  @override
  String get lessonReadingLabel => 'Eine kurze Geschichte';

  @override
  String get lessonGrammarLabel => 'Grammatiktipp';

  @override
  String get lessonCorrection => 'Wiederholung';

  @override
  String get lessonCorrectionHint => 'Üben wir diese Frage noch einmal.';

  @override
  String get lessonGreeting => 'Guten Tag';

  @override
  String get lessonGreetingTeaching =>
      'Mit „Guten Tag“ begrüßt du jemanden tagsüber. Es ist eine höfliche, alltägliche Wendung.';

  @override
  String get lessonGreetingMeaning => 'Good day / Hello';

  @override
  String get lessonFormalQuestion => 'Wie geht es Ihnen?';

  @override
  String get lessonFormalTeaching =>
      '„Wie geht es Ihnen?“ ist eine höfliche Frage nach dem Befinden. „Ihnen“ verwendest du in der formellen Anrede.';

  @override
  String get lessonChoicePrompt =>
      'Welche Wendung bedeutet „Good day / Hello“?';

  @override
  String get lessonChoiceGoodMorning => 'Guten Morgen';

  @override
  String get lessonChoiceGoodNight => 'Gute Nacht';

  @override
  String get lessonWrittenPrompt =>
      'Schreibe „How are you?“ auf formellem Deutsch.';

  @override
  String get lessonWrittenHint => 'Tippe deine Antwort auf Deutsch';

  @override
  String get lessonYourAnswer => 'Deine Antwort';

  @override
  String get lessonListeningPrompt => 'Höre zu und wähle die Begrüßung aus.';

  @override
  String get lessonListeningOrder => 'Höre dir die Reihenfolge an';

  @override
  String get lessonTapLabel => 'Tippen';

  @override
  String get lessonWordBankPrompt => 'Bilde die formelle Frage: „How are you?“';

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
  String get lessonYourSentence => 'Dein Satz';

  @override
  String get lessonWordBankLabel => 'Wortbank';

  @override
  String get lessonWordBankEmpty =>
      'Tippe auf Wörter, um deine Antwort zu bilden';

  @override
  String get lessonWordBankClear => 'Satz leeren';

  @override
  String get lessonReplayAudio => 'Audio abspielen';

  @override
  String get lessonCantListen => 'Kannst du gerade nicht hören?';

  @override
  String get lessonCorrect => 'Richtig!';

  @override
  String get lessonAlmost => 'Fast geschafft';

  @override
  String get lessonAlmostHint => 'Versuch es noch einmal – du bist nah dran.';

  @override
  String get lessonNotQuite => 'Noch nicht ganz. Wir wiederholen das am Ende.';

  @override
  String get lessonTryAgain => 'Noch einmal versuchen';

  @override
  String get lessonCorrectAnswer => 'Richtige Antwort';

  @override
  String get lessonFirstTryScore => 'Erster Versuch';

  @override
  String get lessonXpEarnedLabel => 'XP erhalten';

  @override
  String get lessonCompleteTitle => 'Lektion abgeschlossen!';

  @override
  String get lessonResultMessage => 'Gut gemacht. Lerne weiter Deutsch.';

  @override
  String get lessonResultXpDetail => 'Diese Lektion';

  @override
  String lessonResultScoreDetail(int correct, int total) {
    return '$correct / $total richtig';
  }

  @override
  String lessonXpEarned(int count) {
    return '+$count XP';
  }
}
