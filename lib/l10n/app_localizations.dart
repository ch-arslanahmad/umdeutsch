import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'umDeutsch'**
  String get appTitle;

  /// No description provided for @welcomeHeading.
  ///
  /// In en, this message translates to:
  /// **'Hallo! Let’s learn German.'**
  String get welcomeHeading;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Start from A1 with short lessons, everyday words and practical German dialogues.'**
  String get welcomeDescription;

  /// No description provided for @welcomeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get welcomeNameLabel;

  /// No description provided for @welcomeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get welcomeNameHint;

  /// No description provided for @welcomeNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Just a name. No account needed.'**
  String get welcomeNameHelper;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// No description provided for @loadingPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get loadingPleaseWait;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hallo! Ready to learn?'**
  String get homeGreeting;

  /// No description provided for @homeJourneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your German journey'**
  String get homeJourneyTitle;

  /// No description provided for @homeCourseProgress.
  ///
  /// In en, this message translates to:
  /// **'Course progress'**
  String get homeCourseProgress;

  /// No description provided for @homeLessonsProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} lessons'**
  String homeLessonsProgress(int completed, int total);

  /// No description provided for @homeLearningPath.
  ///
  /// In en, this message translates to:
  /// **'Your learning path'**
  String get homeLearningPath;

  /// No description provided for @homeLessonUpNext.
  ///
  /// In en, this message translates to:
  /// **'LESSON {number} · UP NEXT'**
  String homeLessonUpNext(int number);

  /// No description provided for @homeLessonInProgress.
  ///
  /// In en, this message translates to:
  /// **'LESSON {number} · IN PROGRESS'**
  String homeLessonInProgress(int number);

  /// No description provided for @homeStartLesson.
  ///
  /// In en, this message translates to:
  /// **'Start lesson'**
  String get homeStartLesson;

  /// No description provided for @homeResumeLesson.
  ///
  /// In en, this message translates to:
  /// **'Continue lesson'**
  String get homeResumeLesson;

  /// No description provided for @homeLessonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number} · Complete'**
  String homeLessonCompleted(int number);

  /// No description provided for @homeLessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number} · Locked'**
  String homeLessonLocked(int number);

  /// No description provided for @homeReplayLesson.
  ///
  /// In en, this message translates to:
  /// **'Replay lesson'**
  String get homeReplayLesson;

  /// No description provided for @homeCourseComplete.
  ///
  /// In en, this message translates to:
  /// **'Keep your new German fresh with a short review.'**
  String get homeCourseComplete;

  /// No description provided for @homeCourseCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'You finished your first unit!'**
  String get homeCourseCompleteTitle;

  /// No description provided for @homePractice.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get homePractice;

  /// No description provided for @homeOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get homeOfflineTitle;

  /// No description provided for @homeOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Reconnect and try again.'**
  String get homeOfflineDescription;

  /// No description provided for @homeRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get homeRetry;

  /// No description provided for @homeLocalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load lessons'**
  String get homeLocalDataTitle;

  /// No description provided for @homeLocalDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Try loading your saved course again.'**
  String get homeLocalDataDescription;

  /// No description provided for @progressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Progress unavailable'**
  String get progressUnavailable;

  /// No description provided for @homeLessonHelloTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get homeLessonHelloTitle;

  /// No description provided for @homeLessonHelloGoal.
  ///
  /// In en, this message translates to:
  /// **'Greet someone in German.'**
  String get homeLessonHelloGoal;

  /// No description provided for @homeLessonIntroduceTitle.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself'**
  String get homeLessonIntroduceTitle;

  /// No description provided for @homeLessonIntroduceGoal.
  ///
  /// In en, this message translates to:
  /// **'Say your name and ask someone theirs.'**
  String get homeLessonIntroduceGoal;

  /// No description provided for @homeLessonCafeTitle.
  ///
  /// In en, this message translates to:
  /// **'At a café'**
  String get homeLessonCafeTitle;

  /// No description provided for @homeLessonCafeGoal.
  ///
  /// In en, this message translates to:
  /// **'Order a drink politely in German.'**
  String get homeLessonCafeGoal;

  /// No description provided for @homeLessonShoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get homeLessonShoppingTitle;

  /// No description provided for @homeLessonShoppingGoal.
  ///
  /// In en, this message translates to:
  /// **'Shop for everyday items in German.'**
  String get homeLessonShoppingGoal;

  /// No description provided for @homeLessonDirectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Finding your way'**
  String get homeLessonDirectionsTitle;

  /// No description provided for @homeLessonDirectionsGoal.
  ///
  /// In en, this message translates to:
  /// **'Ask for directions and understand the answer.'**
  String get homeLessonDirectionsGoal;

  /// No description provided for @homePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your German course'**
  String get homePageTitle;

  /// No description provided for @navigationHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navigationHome;

  /// No description provided for @navigationHomeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Startseite'**
  String get navigationHomeTooltip;

  /// No description provided for @navigationPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get navigationPractice;

  /// No description provided for @navigationPracticeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Üben'**
  String get navigationPracticeTooltip;

  /// No description provided for @navigationWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get navigationWords;

  /// No description provided for @navigationWordsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Wörter'**
  String get navigationWordsTooltip;

  /// No description provided for @navigationProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navigationProfile;

  /// No description provided for @navigationProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Profil'**
  String get navigationProfileTooltip;

  /// No description provided for @germanCourse.
  ///
  /// In en, this message translates to:
  /// **'German course'**
  String get germanCourse;

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String streakLabel(int count);

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String streakTitle(num count);

  /// No description provided for @streakCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get streakCurrent;

  /// No description provided for @streakDuration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDuration(num count);

  /// No description provided for @streakStart.
  ///
  /// In en, this message translates to:
  /// **'Start your streak'**
  String get streakStart;

  /// No description provided for @streakThreeDayDescription.
  ///
  /// In en, this message translates to:
  /// **'You practised three days in a row.'**
  String get streakThreeDayDescription;

  /// No description provided for @streakDescription.
  ///
  /// In en, this message translates to:
  /// **'You practised {count} days in a row.'**
  String streakDescription(Object count);

  /// No description provided for @streakStartDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete an exercise in a lesson or Practice to earn your first day.'**
  String get streakStartDescription;

  /// No description provided for @streakFirstDescription.
  ///
  /// In en, this message translates to:
  /// **'Your first day counts. Come back tomorrow to make it two.'**
  String get streakFirstDescription;

  /// No description provided for @streakThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get streakThisWeek;

  /// No description provided for @streakDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get streakDone;

  /// No description provided for @streakMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get streakMissed;

  /// No description provided for @streakLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get streakLater;

  /// No description provided for @streakToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get streakToday;

  /// No description provided for @streakLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading activity'**
  String get streakLoading;

  /// No description provided for @dataWordsLearned.
  ///
  /// In en, this message translates to:
  /// **'Words learned'**
  String get dataWordsLearned;

  /// No description provided for @lessonFeedbackCorrectTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get lessonFeedbackCorrectTitle;

  /// No description provided for @lessonFeedbackIncorrectTitle.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get lessonFeedbackIncorrectTitle;

  /// No description provided for @lessonFeedbackAlmostTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost'**
  String get lessonFeedbackAlmostTitle;

  /// No description provided for @lessonVocabGrammarTitle.
  ///
  /// In en, this message translates to:
  /// **'Useful words and grammar'**
  String get lessonVocabGrammarTitle;

  /// No description provided for @lessonReadDialogue.
  ///
  /// In en, this message translates to:
  /// **'Read the dialogue.'**
  String get lessonReadDialogue;

  /// No description provided for @lessonChooseAnswer.
  ///
  /// In en, this message translates to:
  /// **'Choose one answer.'**
  String get lessonChooseAnswer;

  /// No description provided for @launchTip.
  ///
  /// In en, this message translates to:
  /// **'Learn the article with every noun.'**
  String get launchTip;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String homeWelcome(String name);

  /// No description provided for @experiencePoints.
  ///
  /// In en, this message translates to:
  /// **'{count} XP'**
  String experiencePoints(int count);

  /// No description provided for @genericLearner.
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get genericLearner;

  /// No description provided for @lessonLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this lesson?'**
  String get lessonLeaveTitle;

  /// No description provided for @lessonLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your place is saved. You can pick up where you left off.'**
  String get lessonLeaveBody;

  /// No description provided for @lessonKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep learning'**
  String get lessonKeep;

  /// No description provided for @lessonLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave lesson'**
  String get lessonLeave;

  /// No description provided for @lessonLoading.
  ///
  /// In en, this message translates to:
  /// **'Getting your lesson ready'**
  String get lessonLoading;

  /// No description provided for @lessonLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get lessonLearn;

  /// No description provided for @lessonLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the lesson'**
  String get lessonLoadError;

  /// No description provided for @lessonLoadRetry.
  ///
  /// In en, this message translates to:
  /// **'Try opening the lesson again.'**
  String get lessonLoadRetry;

  /// No description provided for @lessonSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your progress'**
  String get lessonSaveError;

  /// No description provided for @lessonSaveRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again before leaving this lesson.'**
  String get lessonSaveRetry;

  /// No description provided for @lessonSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One listening task was skipped and not scored.} other{{count} listening tasks were skipped and not scored.}}'**
  String lessonSkipped(num count);

  /// No description provided for @lessonRepaired.
  ///
  /// In en, this message translates to:
  /// **'All missed answers corrected. Keep practising to build confidence.'**
  String get lessonRepaired;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Lesson progress'**
  String get lessonProgress;

  /// No description provided for @lessonFix.
  ///
  /// In en, this message translates to:
  /// **'Fix mistakes'**
  String get lessonFix;

  /// No description provided for @lessonAssess.
  ///
  /// In en, this message translates to:
  /// **'Start assessment'**
  String get lessonAssess;

  /// No description provided for @lessonDialogue.
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get lessonDialogue;

  /// No description provided for @lessonWordMeaning.
  ///
  /// In en, this message translates to:
  /// **'Word meaning'**
  String get lessonWordMeaning;

  /// No description provided for @lessonEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get lessonEnglish;

  /// No description provided for @lessonArticle.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get lessonArticle;

  /// No description provided for @lessonNoun.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get lessonNoun;

  /// No description provided for @lessonChooseBoth.
  ///
  /// In en, this message translates to:
  /// **'Choose the article and the word.'**
  String get lessonChooseBoth;

  /// No description provided for @lessonArticleHint.
  ///
  /// In en, this message translates to:
  /// **'Check the article before {noun}.'**
  String lessonArticleHint(Object noun);

  /// No description provided for @lessonSpellingHint.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling. One letter may be missing or different.'**
  String get lessonSpellingHint;

  /// No description provided for @lessonStopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get lessonStopAudio;

  /// No description provided for @lessonImmersionCount.
  ///
  /// In en, this message translates to:
  /// **'3 LEKTIONEN ABGESCHLOSSEN'**
  String get lessonImmersionCount;

  /// No description provided for @lessonImmersionTitle.
  ///
  /// In en, this message translates to:
  /// **'Jetzt auf Deutsch!'**
  String get lessonImmersionTitle;

  /// No description provided for @lessonImmersionBody.
  ///
  /// In en, this message translates to:
  /// **'Your app is now in German so you can practise as you go.'**
  String get lessonImmersionBody;

  /// No description provided for @lessonImmersionPath.
  ///
  /// In en, this message translates to:
  /// **'Change back anytime: tap the mascot, then follow the language path.'**
  String get lessonImmersionPath;

  /// No description provided for @lessonImmersionSteps.
  ///
  /// In en, this message translates to:
  /// **'Profil › Einstellungen › Sprache'**
  String get lessonImmersionSteps;

  /// No description provided for @lessonImmersionContinue.
  ///
  /// In en, this message translates to:
  /// **'Weiter auf Deutsch'**
  String get lessonImmersionContinue;

  /// No description provided for @lessonClose.
  ///
  /// In en, this message translates to:
  /// **'Close lesson'**
  String get lessonClose;

  /// No description provided for @lessonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get lessonContinue;

  /// No description provided for @lessonCheck.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get lessonCheck;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get lessonDone;

  /// No description provided for @lessonExerciseLabel.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get lessonExerciseLabel;

  /// No description provided for @lessonReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'A short story'**
  String get lessonReadingLabel;

  /// No description provided for @lessonGrammarLabel.
  ///
  /// In en, this message translates to:
  /// **'Grammar tip'**
  String get lessonGrammarLabel;

  /// No description provided for @lessonCorrection.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get lessonCorrection;

  /// No description provided for @lessonCorrectionHint.
  ///
  /// In en, this message translates to:
  /// **'Let’s practice that one again.'**
  String get lessonCorrectionHint;

  /// No description provided for @lessonGreeting.
  ///
  /// In en, this message translates to:
  /// **'Guten Tag'**
  String get lessonGreeting;

  /// No description provided for @lessonGreetingTeaching.
  ///
  /// In en, this message translates to:
  /// **'Use “Guten Tag” to greet someone during the day. It is a polite, everyday phrase.'**
  String get lessonGreetingTeaching;

  /// No description provided for @lessonGreetingMeaning.
  ///
  /// In en, this message translates to:
  /// **'Good day / Hello'**
  String get lessonGreetingMeaning;

  /// No description provided for @lessonFormalQuestion.
  ///
  /// In en, this message translates to:
  /// **'Wie geht es Ihnen?'**
  String get lessonFormalQuestion;

  /// No description provided for @lessonFormalTeaching.
  ///
  /// In en, this message translates to:
  /// **'“Wie geht es Ihnen?” is a polite way to ask “How are you?” Use “Ihnen” when speaking formally.'**
  String get lessonFormalTeaching;

  /// No description provided for @lessonChoicePrompt.
  ///
  /// In en, this message translates to:
  /// **'Which phrase means “Good day / Hello”?'**
  String get lessonChoicePrompt;

  /// No description provided for @lessonChoiceGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Guten Morgen'**
  String get lessonChoiceGoodMorning;

  /// No description provided for @lessonChoiceGoodNight.
  ///
  /// In en, this message translates to:
  /// **'Gute Nacht'**
  String get lessonChoiceGoodNight;

  /// No description provided for @lessonWrittenPrompt.
  ///
  /// In en, this message translates to:
  /// **'Write “How are you?” in formal German.'**
  String get lessonWrittenPrompt;

  /// No description provided for @lessonWrittenHint.
  ///
  /// In en, this message translates to:
  /// **'Type your answer in German'**
  String get lessonWrittenHint;

  /// No description provided for @lessonYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get lessonYourAnswer;

  /// No description provided for @lessonListeningPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and choose the greeting you hear.'**
  String get lessonListeningPrompt;

  /// No description provided for @lessonListeningOrder.
  ///
  /// In en, this message translates to:
  /// **'Listen to the order'**
  String get lessonListeningOrder;

  /// No description provided for @lessonTapLabel.
  ///
  /// In en, this message translates to:
  /// **'Tap'**
  String get lessonTapLabel;

  /// No description provided for @lessonWordBankPrompt.
  ///
  /// In en, this message translates to:
  /// **'Build the formal question: “How are you?”'**
  String get lessonWordBankPrompt;

  /// No description provided for @lessonWordWie.
  ///
  /// In en, this message translates to:
  /// **'Wie'**
  String get lessonWordWie;

  /// No description provided for @lessonWordGeht.
  ///
  /// In en, this message translates to:
  /// **'geht'**
  String get lessonWordGeht;

  /// No description provided for @lessonWordEs.
  ///
  /// In en, this message translates to:
  /// **'es'**
  String get lessonWordEs;

  /// No description provided for @lessonWordIhnen.
  ///
  /// In en, this message translates to:
  /// **'Ihnen?'**
  String get lessonWordIhnen;

  /// No description provided for @lessonWordBankAnswer.
  ///
  /// In en, this message translates to:
  /// **'Wie geht es Ihnen?'**
  String get lessonWordBankAnswer;

  /// No description provided for @lessonYourSentence.
  ///
  /// In en, this message translates to:
  /// **'Your sentence'**
  String get lessonYourSentence;

  /// No description provided for @lessonWordBankLabel.
  ///
  /// In en, this message translates to:
  /// **'Word bank'**
  String get lessonWordBankLabel;

  /// No description provided for @lessonWordBankEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap words to build your answer'**
  String get lessonWordBankEmpty;

  /// No description provided for @lessonWordBankClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sentence'**
  String get lessonWordBankClear;

  /// No description provided for @lessonReplayAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get lessonReplayAudio;

  /// No description provided for @lessonCantListen.
  ///
  /// In en, this message translates to:
  /// **'Can’t listen now'**
  String get lessonCantListen;

  /// No description provided for @lessonCorrect.
  ///
  /// In en, this message translates to:
  /// **'That’s right!'**
  String get lessonCorrect;

  /// No description provided for @lessonAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get lessonAlmost;

  /// No description provided for @lessonAlmostHint.
  ///
  /// In en, this message translates to:
  /// **'Try once more — you’re close.'**
  String get lessonAlmostHint;

  /// No description provided for @lessonNotQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite. We’ll review this at the end.'**
  String get lessonNotQuite;

  /// No description provided for @lessonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get lessonTryAgain;

  /// No description provided for @lessonCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get lessonCorrectAnswer;

  /// No description provided for @lessonFirstTryScore.
  ///
  /// In en, this message translates to:
  /// **'First-try score'**
  String get lessonFirstTryScore;

  /// No description provided for @lessonXpEarnedLabel.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get lessonXpEarnedLabel;

  /// No description provided for @lessonCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete!'**
  String get lessonCompleteTitle;

  /// No description provided for @lessonResultMessage.
  ///
  /// In en, this message translates to:
  /// **'Great work. Keep building your German.'**
  String get lessonResultMessage;

  /// No description provided for @lessonResultXpDetail.
  ///
  /// In en, this message translates to:
  /// **'This lesson'**
  String get lessonResultXpDetail;

  /// No description provided for @lessonResultScoreDetail.
  ///
  /// In en, this message translates to:
  /// **'{correct} / {total} correct'**
  String lessonResultScoreDetail(int correct, int total);

  /// No description provided for @lessonXpEarned.
  ///
  /// In en, this message translates to:
  /// **'+{count} XP'**
  String lessonXpEarned(int count);

  /// No description provided for @wordsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search German or English'**
  String get wordsSearchHint;

  /// No description provided for @wordsRecentlyLearned.
  ///
  /// In en, this message translates to:
  /// **'Recently learned'**
  String get wordsRecentlyLearned;

  /// No description provided for @wordsMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 match} other{{count} matches}}'**
  String wordsMatchCount(int count);

  /// No description provided for @wordsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get wordsLoadMore;

  /// No description provided for @wordsClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get wordsClearSearch;

  /// No description provided for @wordsNoMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching words'**
  String get wordsNoMatchesTitle;

  /// No description provided for @wordsNoMatchesDescription.
  ///
  /// In en, this message translates to:
  /// **'Try a different German or English word.'**
  String get wordsNoMatchesDescription;

  /// No description provided for @wordsFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Your words start here'**
  String get wordsFirstTitle;

  /// No description provided for @wordsFirstDescription.
  ///
  /// In en, this message translates to:
  /// **'Finish your first lesson to see the words you learned.'**
  String get wordsFirstDescription;

  /// No description provided for @wordsStartLesson.
  ///
  /// In en, this message translates to:
  /// **'Start a lesson'**
  String get wordsStartLesson;

  /// No description provided for @wordsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load words'**
  String get wordsErrorTitle;

  /// No description provided for @wordsErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try loading your learned words again.'**
  String get wordsErrorDescription;

  /// No description provided for @wordsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading learned words'**
  String get wordsLoading;

  /// No description provided for @wordsMasculine.
  ///
  /// In en, this message translates to:
  /// **'noun, masculine'**
  String get wordsMasculine;

  /// No description provided for @wordsFeminine.
  ///
  /// In en, this message translates to:
  /// **'noun, feminine'**
  String get wordsFeminine;

  /// No description provided for @wordsNeuter.
  ///
  /// In en, this message translates to:
  /// **'noun, neuter'**
  String get wordsNeuter;

  /// No description provided for @wordsAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation unavailable'**
  String get wordsAudioUnavailable;

  /// No description provided for @profileCourseLabel.
  ///
  /// In en, this message translates to:
  /// **'German · A1'**
  String get profileCourseLabel;

  /// No description provided for @profileLessonsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} lessons completed'**
  String profileLessonsCompleted(int completed, int total);

  /// No description provided for @profileStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get profileStreak;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTitleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitleTooltip;

  /// No description provided for @settingsDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get settingsDisplayName;

  /// No description provided for @settingsNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device.'**
  String get settingsNameHelp;

  /// No description provided for @settingsSaveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get settingsSaveName;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sprache'**
  String get settingsLanguageTooltip;

  /// No description provided for @settingsGerman.
  ///
  /// In en, this message translates to:
  /// **'German (Deutsch)'**
  String get settingsGerman;

  /// No description provided for @settingsLanguageHelp.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a label to see it in German.'**
  String get settingsLanguageHelp;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your changes. Try again.'**
  String get settingsSaveError;

  /// No description provided for @settingsImmersionEyebrow.
  ///
  /// In en, this message translates to:
  /// **'SPRACHE'**
  String get settingsImmersionEyebrow;

  /// No description provided for @settingsImmersionTitleA.
  ///
  /// In en, this message translates to:
  /// **'Noch ein bisschen Deutsch?'**
  String get settingsImmersionTitleA;

  /// No description provided for @settingsImmersionBodyA.
  ///
  /// In en, this message translates to:
  /// **'German helps you practise every day. Choose what works for you.'**
  String get settingsImmersionBodyA;

  /// No description provided for @settingsImmersionTitleB.
  ///
  /// In en, this message translates to:
  /// **'Bitte, bitte! Bleib noch ein bisschen bei Deutsch.'**
  String get settingsImmersionTitleB;

  /// No description provided for @settingsImmersionBodyB.
  ///
  /// In en, this message translates to:
  /// **'Pretty please? A little more German! Think German, speak German, be a little German.'**
  String get settingsImmersionBodyB;

  /// No description provided for @settingsKeepGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch behalten'**
  String get settingsKeepGerman;

  /// No description provided for @settingsSwitchEnglish.
  ///
  /// In en, this message translates to:
  /// **'Zu Englisch wechseln'**
  String get settingsSwitchEnglish;

  /// No description provided for @settingsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Empfohlen für die Immersion'**
  String get settingsRecommended;

  /// No description provided for @settingsReassurance.
  ///
  /// In en, this message translates to:
  /// **'Du kannst die Sprache jederzeit wieder ändern.'**
  String get settingsReassurance;

  /// No description provided for @practiceQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String practiceQuestionCount(int count);

  /// No description provided for @practiceMixedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mixed practice'**
  String get practiceMixedTitle;

  /// No description provided for @practiceMixedDescription.
  ///
  /// In en, this message translates to:
  /// **'Read, write, listen and build a sentence.'**
  String get practiceMixedDescription;

  /// No description provided for @practiceStart.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get practiceStart;

  /// No description provided for @practiceMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed questions'**
  String get practiceMissedTitle;

  /// No description provided for @practiceMissedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String practiceMissedCount(int count);

  /// No description provided for @practiceCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get practiceCaughtUp;

  /// No description provided for @practiceVocabTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get practiceVocabTitle;

  /// No description provided for @practiceVocabDescription.
  ///
  /// In en, this message translates to:
  /// **'Articles and pictures'**
  String get practiceVocabDescription;

  /// No description provided for @practiceReadGerman.
  ///
  /// In en, this message translates to:
  /// **'Read in German'**
  String get practiceReadGerman;

  /// No description provided for @practiceAnswerEnglish.
  ///
  /// In en, this message translates to:
  /// **'Answer in English'**
  String get practiceAnswerEnglish;

  /// No description provided for @practiceReadEnglish.
  ///
  /// In en, this message translates to:
  /// **'Read in English'**
  String get practiceReadEnglish;

  /// No description provided for @practiceAnswerGerman.
  ///
  /// In en, this message translates to:
  /// **'Answer in German'**
  String get practiceAnswerGerman;

  /// No description provided for @practiceWriteGerman.
  ///
  /// In en, this message translates to:
  /// **'Write in German'**
  String get practiceWriteGerman;

  /// No description provided for @practiceWriteDescription.
  ///
  /// In en, this message translates to:
  /// **'Translate a short text'**
  String get practiceWriteDescription;

  /// No description provided for @practiceFirstUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to practise?'**
  String get practiceFirstUseTitle;

  /// No description provided for @practiceFirstUseDescription.
  ///
  /// In en, this message translates to:
  /// **'Finish your first lesson to unlock review.'**
  String get practiceFirstUseDescription;

  /// No description provided for @practiceGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get practiceGoHome;

  /// No description provided for @practiceCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice complete'**
  String get practiceCompleteTitle;

  /// No description provided for @practiceReviewedLabel.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get practiceReviewedLabel;

  /// No description provided for @practiceReviewedDetail.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get practiceReviewedDetail;

  /// No description provided for @practiceLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave practice?'**
  String get practiceLeaveTitle;

  /// No description provided for @practiceLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'This round won’t count. You can start again anytime.'**
  String get practiceLeaveBody;

  /// No description provided for @practiceLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave practice'**
  String get practiceLeave;

  /// No description provided for @practiceLoading.
  ///
  /// In en, this message translates to:
  /// **'Getting your practice ready'**
  String get practiceLoading;

  /// No description provided for @practiceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load practice'**
  String get practiceLoadError;

  /// No description provided for @practiceLoadRetry.
  ///
  /// In en, this message translates to:
  /// **'Try opening practice again.'**
  String get practiceLoadRetry;

  /// No description provided for @practiceSaveRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again before leaving practice.'**
  String get practiceSaveRetry;

  /// No description provided for @practiceCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Great work. Keep practising.'**
  String get practiceCompletedMessage;

  /// No description provided for @practiceRepairedMessage.
  ///
  /// In en, this message translates to:
  /// **'All mistakes corrected.'**
  String get practiceRepairedMessage;

  /// No description provided for @practiceNoScoreMessage.
  ///
  /// In en, this message translates to:
  /// **'No questions were scored.'**
  String get practiceNoScoreMessage;

  /// No description provided for @practiceClose.
  ///
  /// In en, this message translates to:
  /// **'Close practice'**
  String get practiceClose;

  /// No description provided for @practiceProgress.
  ///
  /// In en, this message translates to:
  /// **'Practice progress'**
  String get practiceProgress;

  /// No description provided for @practiceListenPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen to the audio'**
  String get practiceListenPrompt;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
