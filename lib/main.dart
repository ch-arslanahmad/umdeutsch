import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/data/learner_preferences.dart';
import 'package:umdeutsch/data/learner_progress.dart';
import 'package:umdeutsch/data/learner_streak.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/lesson/lesson_question.dart';
import 'package:umdeutsch/lesson/lesson_catalog.dart';
import 'package:umdeutsch/lesson/lesson_repository.dart';
import 'package:umdeutsch/navigation/lesson_navigation.dart';
import 'package:umdeutsch/screens/home_screen.dart';
import 'package:umdeutsch/screens/launch_splash_screen.dart';
import 'package:umdeutsch/screens/streak_screen.dart';
import 'package:umdeutsch/screens/welcome_screen.dart';

// runApp runs MyApp which creates learner preferences (localStorage-like storage called SharedPreferences)
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  //
  runApp(MyApp(preferences: LearnerPreferences()));
}

class MyApp extends StatefulWidget {
  const MyApp({required this.preferences, super.key});

  final LearnerPreferences preferences;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final LessonRepository _lessonRepository =
      SharedPreferencesLessonRepository();
  final LearnerProgress _learnerProgress = LearnerProgress();
  final LearnerStreak _learnerStreak = LearnerStreak();
  late Future<_LaunchDestination> _launchDestination = _resolveInitialScreen();

  Future<_LaunchDestination> _resolveInitialScreen() async {
    final localeCode = await widget.preferences.getLocale();
    final hasCompletedWelcome = await widget.preferences.hasCompletedWelcome();
    if (!hasCompletedWelcome) return const _LaunchDestination.welcome();

    final courseState = await _restoreCourseState();
    final completedLessonIds = await _lessonRepository.completedLessonIds();
    final resumeLessonId = courseState.lessons
        .where((lesson) => !completedLessonIds.contains(lesson.id))
        .map((lesson) => lesson.id)
        .firstOrNull;

    final displayName = await widget.preferences.getDisplayName();
    final streakCount = await _learnerStreak.currentCount();
    final experiencePoints = await _lessonRepository.totalXp();
    final learnedWordCount =
        (await _learnerProgress.getLearnedVocabularyIds()).length;
    return _LaunchDestination.home(
      displayName ?? '',
      localeCode,
      courseState,
      resumeLessonId,
      streakCount,
      experiencePoints,
      learnedWordCount,
    );
  }

  // retry launch if the Future fails, e.g. due to a transient error
  void _retryLaunch() {
    setState(() {
      _launchDestination = _resolveInitialScreen();
    });
  }

  // restore the course state from the learner's progress stored in SharedPreferences
  Future<HomeCourseState> _restoreCourseState() async {
    final completed = await _learnerProgress.getCompletedLessonsIds();
    const initial = HomeCourseState.zeroProgress();
    final lessonIds = initial.lessons.map((l) => l.id).toList();
    final current = _learnerProgress.getCurrentLessonId(lessonIds, completed);

    return HomeCourseState(
      lessons: lessonIds.map((id) {
        final status = completed.contains(id)
            ? HomeLessonStatus.completed
            : id == current
            ? HomeLessonStatus.current
            : HomeLessonStatus.locked;
        return HomeLessonState(id: id, status: status);
      }).toList(),
    );
  }

  Future<void> _openLesson(BuildContext context, String lessonId) async {
    final result = await Navigator.of(context).push<LessonResult?>(
      lessonRoute(
        lessonId: lessonId,
        onClose: () => Navigator.of(context).pop(),
        onComplete: (result) => Navigator.of(context).pop(result),
        onActivityQualified: _learnerStreak.recordQualifyingActivity,
      ),
    );
    if (result == null) {
      if (!mounted) return;
      setState(() => _launchDestination = _resolveInitialScreen());
      return;
    }

    await _lessonRepository.completeLesson(result);
    await _learnerProgress.markLessonCompleted(result.lessonId);
    if (result.eligibleScoredCount > 0) {
      await _learnerStreak.recordQualifyingActivity();
      final vocabulary =
          LessonCatalog.find(result.lessonId)?.vocabulary ?? const [];
      await _learnerProgress.markVocabularyLearned(
        vocabulary.map((word) => word.id),
      );
    }
    if (!mounted) return;
    setState(() {
      _launchDestination = _resolveInitialScreen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_LaunchDestination>(
      // rebuilds the UI when its Future changes state
      future: _launchDestination,
      builder: (context, snapshot) {
        return MaterialApp(
          title: 'umDeutsch',
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(snapshot.data?.localeCode ?? 'en'),
          home: Builder(
            builder: (context) {
              // function on how to build the UI based on the snapshot of the Future
              // snapshot gives the current state of the Future, which can be loading, done, or error
              if (snapshot.connectionState != ConnectionState.done) {
                return const LaunchSplashScreen();
              }

              // also handles the case where the Future completes with an error
              if (snapshot.hasError) {
                // we would have the localization context
                // because inside the MaterialApp builder, so we can use AppLocalizations.of(context) to get the localized strings
                final strings = AppLocalizations.of(context)!;

                return PageRecoveryView(
                  title: strings.homeLocalDataTitle,
                  description: strings.homeLocalDataDescription,
                  icon: const IconData(
                    0xe4e2,
                    fontFamily: 'PhosphorRegular',
                    fontPackage: 'umdeutsch',
                  ),
                  retryLabel: strings.homeRetry,
                  onRetry: _retryLaunch,
                  isCritical: true,
                );
              }

              final destination = snapshot.data!; // throw an error if null
              if (destination.displayName case final displayName?) {
                return HomeScreen(
                  displayName: displayName,
                  courseState: destination.courseState,
                  resumeLessonId: destination.resumeLessonId,
                  onLessonSelected: (lessonId) =>
                      _openLesson(context, lessonId),
                  onResumeLessonSelected: (lessonId) =>
                      _openLesson(context, lessonId),
                  streakCount: destination.streakCount,
                  experiencePoints: destination.experiencePoints,
                  learnedWordCount: destination.learnedWordCount,
                  onStreakPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => StreakScreen(
                        streak: _learnerStreak,
                        onDone: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                );
              }
              return WelcomeScreen(
                onComplete: widget.preferences.completeWelcome,
              );
            },
          ),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class _LaunchDestination {
  final String localeCode;
  final HomeCourseState courseState;
  final String? displayName;
  final String? resumeLessonId;

  // if welcome, then default language is english and no name yet, and the course state is zero progress.
  const _LaunchDestination.welcome()
    : localeCode = 'en',
      displayName = null,
      courseState = const HomeCourseState.zeroProgress(),
      resumeLessonId = null,
      streakCount = 0,
      experiencePoints = 0,
      learnedWordCount = 0;

  const _LaunchDestination.home(
    this.displayName,
    this.localeCode,
    this.courseState,
    this.resumeLessonId,
    this.streakCount,
    this.experiencePoints,
    this.learnedWordCount,
  );

  final int streakCount;
  final int experiencePoints;
  final int learnedWordCount;
}
