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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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
