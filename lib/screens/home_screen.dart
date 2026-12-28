import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/learner_top_bar.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/core/widgets/progress_bar.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

part 'home_connected_view.dart';
part 'home_course_summary.dart';
part 'home_roadmap.dart';
part 'home_loading_view.dart';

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
      HomeConnectionState.disconnected => PageRecoveryView(
        title: AppLocalizations.of(context)!.homeOfflineTitle,
        description: AppLocalizations.of(context)!.homeOfflineDescription,
        icon: Icons.cloud_off_outlined,
        retryLabel: AppLocalizations.of(context)!.homeRetry,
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
