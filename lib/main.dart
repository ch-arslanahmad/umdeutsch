import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/data/learner_preferences.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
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
          showDragHandle: true,
          builder: (context) => PopScope(
            canPop: false,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.lessonImmersionCount,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Text(
                      strings.lessonImmersionTitle,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.lessonImmersionBody,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.actionSecondaryHover,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(strings.lessonImmersionPath),
                          const SizedBox(height: 8),
                          Text(
                            strings.lessonImmersionSteps,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      buttonText: strings.lessonImmersionContinue,
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ],
                ),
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
                if (snapshot.connectionState == ConnectionState.done &&
                    (destination.resultLesson != null ||
                        destination.celebration != null ||
                        destination.notice)) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _continuePending(context, destination),
                  );
                }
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
      notice = false;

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
  );

  final String? resultLesson, celebration;
  final bool notice;
  final int streakCount;
  final int experiencePoints;
  final int learnedWordCount;
}
