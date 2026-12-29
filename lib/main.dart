import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/data/learner_preferences.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
import 'package:umdeutsch/core/widgets/page_connection_gate.dart';
import 'package:umdeutsch/core/widgets/profile_immersion_dialog.dart';
import 'package:umdeutsch/navigation/app_page_route.dart';
import 'package:umdeutsch/lesson/practice_catalog.dart';
import 'package:umdeutsch/lesson/practice_repository.dart';
import 'package:umdeutsch/screens/lesson_screen.dart';
import 'package:umdeutsch/screens/practice_screen.dart';
import 'package:umdeutsch/screens/profile_screen.dart';
import 'package:umdeutsch/screens/settings_screen.dart';
import 'package:umdeutsch/screens/words_screen.dart';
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
  late final _progress = widget.preferences.progress;
  late final _lessonRepository = SharedPreferencesLessonRepository(
    progress: _progress,
  );
  late final _learnerStreak = LearnerStreak(progress: _progress);
  bool _navigating = false;
  MainDestination _selectedDestination = MainDestination.home;
  final _visitedDestinations = <MainDestination>{MainDestination.home};
  late Future<_LaunchDestination> _launchDestination = _resolveInitialScreen();

  Future<_LaunchDestination> _resolveInitialScreen() async {
    if (!await widget.preferences.hasCompletedWelcome()) {
      return const _LaunchDestination.welcome();
    }
    final record = await _progress.read();
    const initial = HomeCourseState.zeroProgress();
    final current = initial.lessons
        .where((l) => !record.completed.contains(l.id))
        .firstOrNull
        ?.id;
    final course = HomeCourseState(
      lessons: [
        for (final lesson in initial.lessons)
          HomeLessonState(
            id: lesson.id,
            status: record.completed.contains(lesson.id)
                ? HomeLessonStatus.completed
                : lesson.id == current
                ? HomeLessonStatus.current
                : HomeLessonStatus.locked,
          ),
      ],
    );
    // A damaged draft belongs to lesson recovery, not the launch screen.
    var hasProgress = false;
    if (current != null) {
      try {
        hasProgress =
            (await _lessonRepository.loadSession(
              current,
              LessonCatalog.find(current)!.questions,
            ))?.hasProgress ==
            true;
      } catch (_) {
        hasProgress = record.sessions.containsKey(current);
      }
    }
    final unfinishedResult = record.sessions.entries
        .where(
          (entry) => entry.value is Map && entry.value['phase'] == 'complete',
        )
        .firstOrNull
        ?.key;
    return _LaunchDestination.home(
      await widget.preferences.getDisplayName() ?? '',
      record.locale,
      course,
      hasProgress ? current : null,
      LearnerStreak.countForDates(record.dates, DateTime.now()),
      record.totalXp,
      record.vocabulary.length,
      record.receipt?['lesson'] ?? unfinishedResult,
      record.celebration,
      record.notice,
      Set.unmodifiable(record.completed),
      Set.unmodifiable(record.vocabulary),
      Set.unmodifiable(record.missedQuestionIds),
      record.confirmationVariant,
    );
  }

  // retry launch if the Future fails, e.g. due to a transient error
  void _retryLaunch() {
    setState(() {
      _launchDestination = _resolveInitialScreen();
    });
  }

  Future<void> _openLesson(BuildContext context, String lessonId) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await Navigator.of(context).push<LessonResult?>(
        lessonRoute(
          lessonId: lessonId,
          repository: _lessonRepository,
          onClose: () => Navigator.of(context).pop(),
          onComplete: (result) => Navigator.of(context).pop(result),
        ),
      );
    } finally {
      _navigating = false;
      if (mounted) _retryLaunch();
    }
  }

  void _selectDestination(MainDestination destination) {
    if (_selectedDestination == destination) return;
    setState(() {
      _selectedDestination = destination;
      _visitedDestinations.add(destination);
    });
  }

  Future<void> _openPractice(
    BuildContext context,
    _LaunchDestination destination,
    PracticeActivity activity,
  ) async {
    if (_navigating) return;
    final questions = PracticeCatalog.questionsFor(
      activity,
      destination.completedLessonIds,
      destination.missedQuestionIds,
    );
    if (questions.isEmpty) return;
    _navigating = true;
    try {
      await Navigator.of(context).push<LessonResult?>(
        AppPageRoute<LessonResult?>(
          builder: (routeContext) => LessonScreen(
            lessonId: 'practice-${activity.name}',
            practiceQuestions: questions,
            repository: PracticeRepository(
              progress: _progress,
              isMissedReview: activity == PracticeActivity.missed,
            ),
            onClose: () => Navigator.of(routeContext).pop(),
            onComplete: (result) => Navigator.of(routeContext).pop(result),
          ),
        ),
      );
    } finally {
      _navigating = false;
      if (mounted) _retryLaunch();
    }
  }

  Future<void> _openStreak(BuildContext context) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await Navigator.of(context).push<void>(
        AppPageRoute<void>(
          builder: (routeContext) => PageConnectionGate(
            child: StreakScreen(
              streak: _learnerStreak,
              onDone: () => Navigator.of(routeContext).pop(),
            ),
          ),
        ),
      );
    } finally {
      _navigating = false;
      if (mounted) _retryLaunch();
    }
  }

  Future<void> _openSettings(
    BuildContext context,
    _LaunchDestination destination,
  ) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await Navigator.of(context).push<void>(
        AppPageRoute<void>(
          builder: (routeContext) => PageConnectionGate(
            child: SettingsScreen(
              displayName: destination.displayName ?? '',
              localeCode: destination.localeCode,
              confirmationVariant: destination.confirmationVariant,
              onSaveName: (name) async {
                await widget.preferences.setDisplayName(name);
                if (mounted) _retryLaunch();
              },
              onLocaleChanged: (code) async {
                await widget.preferences.setLocale(code);
                if (mounted) _retryLaunch();
              },
              onConfirmShown: (next) => _progress.update(
                (record) => record.confirmationVariant = next,
              ),
              onBack: () => Navigator.of(routeContext).pop(),
            ),
          ),
        ),
      );
    } finally {
      _navigating = false;
      if (mounted) _retryLaunch();
    }
  }

  Future<void> _continuePending(
    BuildContext context,
    _LaunchDestination destination,
  ) async {
    if (!context.mounted || _navigating || !ModalRoute.of(context)!.isCurrent) {
      return;
    }
    if (destination.resultLesson case final id?) {
      await _openLesson(context, id);
      return;
    }
    _navigating = true;
    try {
      if (destination.celebration case final date?) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (context) => StreakScreen(
              streak: _learnerStreak,
              todayOverride: DateTime.parse(date),
              onDone: () => Navigator.pop(context),
            ),
          ),
        );
        await _progress.update((record) {
          if (record.celebration == date) record.celebration = null;
        });
      } else if (destination.notice) {
        final strings = AppLocalizations.of(context)!;
        final acknowledged = await showModalBottomSheet<bool>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          isDismissible: false,
          enableDrag: false,
          showDragHandle: false,
          backgroundColor: AppTheme.surfaceBase,
          barrierColor: AppTheme.surfaceBase,
          shape: const RoundedRectangleBorder(),
          sheetAnimationStyle: MediaQuery.of(context).disableAnimations
              ? AnimationStyle.noAnimation
              : null,
          builder: (sheetContext) => PopScope(
            canPop: false,
            child: SizedBox(
              height: MediaQuery.sizeOf(sheetContext).height,
              child: ProfileImmersionDialog(
                eyebrow: strings.lessonImmersionCount,
                title: strings.lessonImmersionTitle,
                description: strings.lessonImmersionBody,
                guideDescription: strings.lessonImmersionPath,
                guideSteps: const [
                  (label: 'Profil', translation: 'Profile'),
                  (label: 'Einstellungen', translation: 'Settings'),
                  (label: 'Sprache', translation: 'Language'),
                ],
                primaryLabel: strings.lessonImmersionContinue,
                onPrimary: () => Navigator.of(sheetContext).pop(true),
              ),
            ),
          ),
        );
        if (acknowledged == true) {
          await _progress.update((record) => record.notice = false);
        }
      }
      if (mounted) _retryLaunch();
    } catch (error, stack) {
      if (mounted) {
        setState(() => _launchDestination = Future.error(error, stack));
      }
    } finally {
      _navigating = false;
    }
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
              if (snapshot.connectionState != ConnectionState.done &&
                  !snapshot.hasData) {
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
                  icon: const IconData(0xe4e2, fontFamily: 'PhosphorRegular'),
                  retryLabel: strings.homeRetry,
                  onRetry: _retryLaunch,
                  isCritical: true,
                );
              }

              final destination = snapshot.data!; // throw an error if null
              if (destination.displayName case final displayName?) {
                if (snapshot.connectionState == ConnectionState.done &&
                    (destination.resultLesson != null ||
                        destination.celebration != null ||
                        destination.notice)) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _continuePending(context, destination),
                  );
                }
                return IndexedStack(
                  index: _selectedDestination.index,
                  sizing: StackFit.expand,
                  children: [
                    for (final tab in MainDestination.values)
                      if (!_visitedDestinations.contains(tab))
                        const SizedBox.shrink()
                      else
                        switch (tab) {
                          MainDestination.home => HomeScreen(
                            displayName: displayName,
                            courseState: destination.courseState,
                            resumeLessonId: destination.resumeLessonId,
                            onLessonSelected: (lessonId) =>
                                _openLesson(context, lessonId),
                            onResumeLessonSelected: (lessonId) =>
                                _openLesson(context, lessonId),
                            onPracticeSelected: () =>
                                _selectDestination(MainDestination.practice),
                            onDestinationSelected: _selectDestination,
                            streakCount: destination.streakCount,
                            experiencePoints: destination.experiencePoints,
                            learnedWordCount: destination.learnedWordCount,
                            onStreakPressed: () => _openStreak(context),
                          ),
                          MainDestination.practice => PracticeScreen(
                            displayName: displayName,
                            streakCount: destination.streakCount,
                            experiencePoints: destination.experiencePoints,
                            completedLessonIds: destination.completedLessonIds,
                            missedQuestionIds: destination.missedQuestionIds,
                            onDestinationSelected: _selectDestination,
                            onStreakPressed: () => _openStreak(context),
                            onStartActivity: (activity) =>
                                _openPractice(context, destination, activity),
                          ),
                          MainDestination.words => WordsScreen(
                            displayName: displayName,
                            streakCount: destination.streakCount,
                            experiencePoints: destination.experiencePoints,
                            learnedWordIds: destination.learnedWordIds,
                            active:
                                _selectedDestination == MainDestination.words,
                            onDestinationSelected: _selectDestination,
                            onStreakPressed: () => _openStreak(context),
                            onRetry: () async => _retryLaunch(),
                          ),
                          MainDestination.profile => PageConnectionGate(
                            child: ProfileScreen(
                              displayName: displayName,
                              streakCount: destination.streakCount,
                              experiencePoints: destination.experiencePoints,
                              learnedWordCount: destination.learnedWordCount,
                              completedLessonCount:
                                  destination.courseState.completedLessons,
                              totalLessonCount:
                                  destination.courseState.lessons.length,
                              onDestinationSelected: _selectDestination,
                              onStreakPressed: () => _openStreak(context),
                              onSettings: () =>
                                  _openSettings(context, destination),
                            ),
                          ),
                        },
                  ],
                );
              }
              return WelcomeScreen(
                onComplete: (name) async {
                  await widget.preferences.completeWelcome(name);
                  if (mounted) _retryLaunch();
                },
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
      learnedWordCount = 0,
      resultLesson = null,
      celebration = null,
      notice = false,
      completedLessonIds = const {},
      learnedWordIds = const {},
      missedQuestionIds = const {},
      confirmationVariant = 0;

  const _LaunchDestination.home(
    this.displayName,
    this.localeCode,
    this.courseState,
    this.resumeLessonId,
    this.streakCount,
    this.experiencePoints,
    this.learnedWordCount,
    this.resultLesson,
    this.celebration,
    this.notice,
    this.completedLessonIds,
    this.learnedWordIds,
    this.missedQuestionIds,
    this.confirmationVariant,
  );

  final String? resultLesson, celebration;
  final bool notice;
  final int streakCount;
  final int experiencePoints;
  final int learnedWordCount;
  final Set<String> completedLessonIds, learnedWordIds, missedQuestionIds;
  final int confirmationVariant;
}
