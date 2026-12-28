import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/learner_top_bar.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

enum HomeConnectionState { checking, connected, disconnected }

enum HomeLessonStatus { completed, current, locked }

class HomeLessonState {
  const HomeLessonState({required this.id, required this.status});

  final String id;
  final HomeLessonStatus status;
}

class HomeCourseState {
  const HomeCourseState({required this.lessons});

  const HomeCourseState.zeroProgress()
    : lessons = const [
        HomeLessonState(id: 'hello', status: HomeLessonStatus.current),
        HomeLessonState(
          id: 'introduce-yourself',
          status: HomeLessonStatus.locked,
        ),
        HomeLessonState(id: 'cafe', status: HomeLessonStatus.locked),
        HomeLessonState(id: 'shopping', status: HomeLessonStatus.locked),
        HomeLessonState(
          id: 'finding-your-way',
          status: HomeLessonStatus.locked,
        ),
      ];

  const HomeCourseState.completedFirst()
    : lessons = const [
        HomeLessonState(id: 'hello', status: HomeLessonStatus.completed),
        HomeLessonState(
          id: 'introduce-yourself',
          status: HomeLessonStatus.current,
        ),
        HomeLessonState(id: 'cafe', status: HomeLessonStatus.locked),
        HomeLessonState(id: 'shopping', status: HomeLessonStatus.locked),
        HomeLessonState(
          id: 'finding-your-way',
          status: HomeLessonStatus.locked,
        ),
      ];

  const HomeCourseState.resume()
    : lessons = const [
        HomeLessonState(id: 'hello', status: HomeLessonStatus.completed),
        HomeLessonState(
          id: 'introduce-yourself',
          status: HomeLessonStatus.completed,
        ),
        HomeLessonState(id: 'cafe', status: HomeLessonStatus.current),
        HomeLessonState(id: 'shopping', status: HomeLessonStatus.locked),
        HomeLessonState(
          id: 'finding-your-way',
          status: HomeLessonStatus.locked,
        ),
      ];

  const HomeCourseState.courseComplete()
    : lessons = const [
        HomeLessonState(id: 'hello', status: HomeLessonStatus.completed),
        HomeLessonState(
          id: 'introduce-yourself',
          status: HomeLessonStatus.completed,
        ),
        HomeLessonState(id: 'cafe', status: HomeLessonStatus.completed),
        HomeLessonState(id: 'shopping', status: HomeLessonStatus.completed),
        HomeLessonState(
          id: 'finding-your-way',
          status: HomeLessonStatus.completed,
        ),
      ];

  final List<HomeLessonState> lessons;

  int get completedLessons => lessons
      .where((lesson) => lesson.status == HomeLessonStatus.completed)
      .length;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.displayName,
    this.courseState = const HomeCourseState.zeroProgress(),
    this.onLessonSelected,
    this.onDestinationSelected,
    this.initialConnection,
    this.internetConnection,
    super.key,
  });

  final String displayName;
  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;
  final ValueChanged<MainDestination>? onDestinationSelected;
  final HomeConnectionState? initialConnection;
  final InternetConnection? internetConnection;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final InternetConnection _internetConnection =
      widget.internetConnection ?? InternetConnection();
  late HomeConnectionState _connectionState =
      widget.initialConnection ?? HomeConnectionState.checking;
  StreamSubscription<InternetStatus>? _connectionSubscription;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialConnection == null) {
      _connectionSubscription = _internetConnection.onStatusChange.listen(
        _handleStatusChange,
      );
      _checkConnection();
    }
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    super.dispose();
  }

  void _handleStatusChange(InternetStatus status) {
    if (!mounted) return;
    setState(() {
      _connectionState = status == InternetStatus.connected
          ? HomeConnectionState.connected
          : HomeConnectionState.disconnected;
    });
  }

  Future<void> _checkConnection() async {
    if (mounted && _connectionState != HomeConnectionState.checking) {
      setState(() => _isRetrying = true);
    }
    try {
      final isConnected = await _internetConnection.hasInternetAccess;
      if (!mounted) return;
      setState(() {
        _connectionState = isConnected
            ? HomeConnectionState.connected
            : HomeConnectionState.disconnected;
        _isRetrying = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _connectionState = HomeConnectionState.disconnected;
        _isRetrying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (_connectionState) {
      HomeConnectionState.checking => const _HomeLoadingView(),
      HomeConnectionState.disconnected => _HomeRecoveryView(
        isRetrying: _isRetrying,
        onRetry: _checkConnection,
      ),
      HomeConnectionState.connected => _ConnectedHome(
        displayName: widget.displayName,
        courseState: widget.courseState,
        onLessonSelected: widget.onLessonSelected,
        onDestinationSelected: widget.onDestinationSelected,
      ),
    };
  }
}

class _ConnectedHome extends StatelessWidget {
  const _ConnectedHome({
    required this.displayName,
    required this.courseState,
    this.onLessonSelected,
    this.onDestinationSelected,
  });

  final String displayName;
  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;
  final ValueChanged<MainDestination>? onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final name = displayName.trim().isEmpty
        ? strings.genericLearner
        : displayName.trim();

    return Scaffold(
      appBar: LearnerTopBar(
        displayName: name,
        streakCount: 0,
        experiencePoints: 0,
      ),
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.home,
        onDestinationSelected: onDestinationSelected,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: _HomeContent(
            courseState: courseState,
            onLessonSelected: onLessonSelected,
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.courseState, this.onLessonSelected});

  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final progress = courseState.completedLessons / courseState.lessons.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.homeGreeting,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: const Color(0xFF35544D)),
        ),
        const SizedBox(height: 4),
        Text(
          strings.homeJourneyTitle,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 2),
        Text('A1', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              strings.homeCourseProgress,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: const Color(0xFF35544D)),
            ),
            Text(
              strings.homeLessonsProgress(
                courseState.completedLessons,
                courseState.lessons.length,
              ),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _HomeProgressBar(value: progress),
        const SizedBox(height: 16),
        Text(
          strings.homeLearningPath,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 28 / 22,
          ),
        ),
        const SizedBox(height: 12),
        _HomeRoadmap(
          courseState: courseState,
          onLessonSelected: onLessonSelected,
        ),
      ],
    );
  }
}

class _HomeProgressBar extends StatelessWidget {
  const _HomeProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFDCE6DC),
          borderRadius: BorderRadius.circular(7),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0BA86A), Color(0xFF0E6D4D)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeRoadmap extends StatelessWidget {
  const _HomeRoadmap({required this.courseState, this.onLessonSelected});

  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final hasCurrent = courseState.lessons.any(
      (lesson) => lesson.status == HomeLessonStatus.current,
    );

    return Stack(
      children: [
        if (courseState.lessons.length > 1)
          Positioned(
            left: 17,
            top: 18,
            bottom: 18,
            child: Container(width: 2, color: const Color(0xFFD2DDD5)),
          ),
        Column(
          children: [
            for (var index = 0; index < courseState.lessons.length; index++)
              _HomeLessonRow(
                lesson: courseState.lessons[index],
                lessonNumber: index + 1,
                strings: strings,
                onLessonSelected: onLessonSelected,
              ),
            if (!hasCurrent) ...[
              const SizedBox(height: 8),
              _CourseCompleteMessage(strings: strings),
            ],
          ],
        ),
      ],
    );
  }
}

class _HomeLessonRow extends StatelessWidget {
  const _HomeLessonRow({
    required this.lesson,
    required this.lessonNumber,
    required this.strings,
    this.onLessonSelected,
  });

  final HomeLessonState lesson;
  final int lessonNumber;
  final AppLocalizations strings;
  final ValueChanged<String>? onLessonSelected;

  String _title() {
    return switch (lesson.id) {
      'hello' => strings.homeLessonHelloTitle,
      'introduce-yourself' => strings.homeLessonIntroduceTitle,
      'cafe' => strings.homeLessonCafeTitle,
      'shopping' => strings.homeLessonShoppingTitle,
      'finding-your-way' => strings.homeLessonDirectionsTitle,
      _ => lesson.id,
    };
  }

  String _goal() {
    return switch (lesson.id) {
      'hello' => strings.homeLessonHelloGoal,
      'introduce-yourself' => strings.homeLessonIntroduceGoal,
      'cafe' => strings.homeLessonCafeGoal,
      'shopping' => strings.homeLessonShoppingGoal,
      'finding-your-way' => strings.homeLessonDirectionsGoal,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isCurrent = lesson.status == HomeLessonStatus.current;
    final marker = _RoadmapMarker(status: lesson.status);

    return Padding(
      padding: EdgeInsets.only(bottom: isCurrent ? 12 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Padding(
              padding: EdgeInsets.only(top: isCurrent ? 12 : 0),
              child: marker,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isCurrent
                ? _CurrentLessonCard(
                    title: _title(),
                    goal: _goal(),
                    lessonNumber: lessonNumber,
                    onPressed: onLessonSelected == null
                        ? null
                        : () => onLessonSelected!(lesson.id),
                    strings: strings,
                  )
                : _FinishedOrLockedLesson(
                    title: _title(),
                    lessonNumber: lessonNumber,
                    status: lesson.status,
                    strings: strings,
                    onReplay: lesson.status == HomeLessonStatus.completed
                        ? () => onLessonSelected?.call(lesson.id)
                        : null,
                  ),
          ),
        ],
      ),
    );
  }
}

class _RoadmapMarker extends StatelessWidget {
  const _RoadmapMarker({required this.status});

  final HomeLessonStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      HomeLessonStatus.current => Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFFFF8000),
          shape: BoxShape.circle,
          border: Border.fromBorderSide(BorderSide(color: Color(0xFF142D37))),
        ),
        child: Center(
          child: Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Color(0xFFFFD45A),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      HomeLessonStatus.completed => Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFF0E6D4D),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 22),
      ),
      HomeLessonStatus.locked => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF3),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFD2DDD5)),
        ),
        child: const Icon(
          Icons.lock_outline,
          color: Color(0xFF657D73),
          size: 19,
        ),
      ),
    };
  }
}

class _CurrentLessonCard extends StatelessWidget {
  const _CurrentLessonCard({
    required this.title,
    required this.goal,
    required this.lessonNumber,
    required this.onPressed,
    required this.strings,
  });

  final String title;
  final String goal;
  final int lessonNumber;
  final VoidCallback? onPressed;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: Color(0xFFD2DDD5)),
          right: BorderSide(color: Color(0xFFD2DDD5)),
          top: BorderSide(color: Color(0xFFD2DDD5)),
          bottom: BorderSide(color: Color(0xFFD2DDD5), width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.homeLessonUpNext(lessonNumber),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: const Color(0xFF0E6D4D),
              fontSize: 12,
              height: 18 / 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontFamily: 'Manrope',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 28 / 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            goal,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF35544D),
              fontSize: 14,
              height: 20 / 14,
            ),
          ),
          const SizedBox(height: 8),
          AppButton(
            buttonText: strings.homeStartLesson,
            leadingIcon: Icons.play_arrow_rounded,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class _FinishedOrLockedLesson extends StatelessWidget {
  const _FinishedOrLockedLesson({
    required this.title,
    required this.lessonNumber,
    required this.status,
    required this.strings,
    this.onReplay,
  });

  final String title;
  final int lessonNumber;
  final HomeLessonStatus status;
  final AppLocalizations strings;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    final isCompleted = status == HomeLessonStatus.completed;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 49),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: 'Manrope',
                    fontWeight: FontWeight.w700,
                    color: isCompleted
                        ? const Color(0xFF142D37)
                        : const Color(0xFF35544D),
                  ),
                ),
                Text(
                  isCompleted
                      ? strings.homeLessonCompleted(lessonNumber)
                      : strings.homeLessonLocked(lessonNumber),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF35544D),
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
          if (isCompleted)
            IconButton(
              tooltip: strings.homeReplayLesson,
              onPressed: onReplay,
              icon: const Icon(Icons.refresh, size: 24),
              color: const Color(0xFF35544D),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              padding: EdgeInsets.zero,
            ),
        ],
      ),
    );
  }
}

class _CourseCompleteMessage extends StatelessWidget {
  const _CourseCompleteMessage({required this.strings});

  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4CC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        strings.homeCourseComplete,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: _HomeSkeleton());
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBlock(width: 120, height: 18),
            SizedBox(height: 12),
            _SkeletonBlock(width: 250, height: 36),
            SizedBox(height: 28),
            _SkeletonBlock(width: double.infinity, height: 14),
            SizedBox(height: 28),
            _SkeletonBlock(width: 180, height: 28),
            SizedBox(height: 16),
            _SkeletonBlock(width: double.infinity, height: 180),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE1E7DF),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _HomeRecoveryView extends StatelessWidget {
  const _HomeRecoveryView({required this.isRetrying, required this.onRetry});

  final bool isRetrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 16),
                Text(
                  strings.homeOfflineTitle,
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.homeOfflineDescription,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: const Color(0xFF35544D)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 160,
                  child: AppButton(
                    buttonText: strings.homeRetry,
                    onPressed: onRetry,
                    isLoading: isRetrying,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Home · zero progress · English',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeEnglishPreview() {
  return wrapAppPreview(
    const HomeScreen(
      displayName: 'Alex',
      initialConnection: HomeConnectionState.connected,
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Home · zero progress · German 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeGermanPreview() {
  return wrapAppPreview(
    const HomeScreen(
      displayName: 'Alexander von Deutschland',
      initialConnection: HomeConnectionState.connected,
    ),
    locale: const Locale('de'),
  );
}

@Preview(name: 'Home · resume state', group: 'Pages', size: Size(390, 844))
Widget homeResumePreview() {
  return wrapAppPreview(
    const HomeScreen(
      displayName: 'Alex',
      courseState: HomeCourseState.resume(),
      initialConnection: HomeConnectionState.connected,
    ),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Home · course complete', group: 'Pages', size: Size(390, 844))
Widget homeCourseCompletePreview() {
  return wrapAppPreview(
    const HomeScreen(
      displayName: 'Alex',
      courseState: HomeCourseState.courseComplete(),
      initialConnection: HomeConnectionState.connected,
    ),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Home · offline recovery', group: 'States', size: Size(390, 844))
Widget homeOfflinePreview() {
  return wrapAppPreview(
    const HomeScreen(
      displayName: 'Alex',
      initialConnection: HomeConnectionState.disconnected,
    ),
    locale: const Locale('en'),
  );
}
