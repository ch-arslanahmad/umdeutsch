import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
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

const _cloudSlashIcon = IconData(
  0xe1b6,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _databaseIcon = IconData(
  0xe1de,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);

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
    this.resumeLessonId,
    this.onResumeLessonSelected,
    this.onPracticeSelected,
    this.onDestinationSelected,
    this.initialConnection,
    this.internetConnection,
    super.key,
  });

  final String displayName;
  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;

  /// Identifies a saved in-progress lesson; the saved position remains owned by the caller.
  final String? resumeLessonId;
  final ValueChanged<String>? onResumeLessonSelected;
  final VoidCallback? onPracticeSelected;
  final ValueChanged<MainDestination>? onDestinationSelected;
  final HomeConnectionState? initialConnection;
  final InternetConnection? internetConnection;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Startup can show this when the local learner record cannot be restored.
class HomeLocalDataRecoveryView extends StatelessWidget {
  const HomeLocalDataRecoveryView({
    required this.onRetry,
    this.isRetrying = false,
    super.key,
  });

  final VoidCallback onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return PageRecoveryView(
      title: strings.homeLocalDataTitle,
      description: strings.homeLocalDataDescription,
      icon: _databaseIcon,
      retryLabel: strings.homeRetry,
      onRetry: onRetry,
      isRetrying: isRetrying,
    );
  }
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
        icon: _cloudSlashIcon,
        retryLabel: AppLocalizations.of(context)!.homeRetry,
        isRetrying: _isRetrying,
        onRetry: _checkConnection,
      ),
      HomeConnectionState.connected => _ConnectedHome(
        displayName: widget.displayName,
        courseState: widget.courseState,
        onLessonSelected: widget.onLessonSelected,
        resumeLessonId: widget.resumeLessonId,
        onResumeLessonSelected: widget.onResumeLessonSelected,
        onPracticeSelected: widget.onPracticeSelected,
        onDestinationSelected: widget.onDestinationSelected,
      ),
    };
  }
}

Widget _homePreview({
  required Locale locale,
  required HomeCourseState courseState,
  String? resumeLessonId,
  bool complete = false,
}) {
  return wrapAppPreview(
    HomeScreen(
      displayName: 'Alexander von Deutschland',
      courseState: courseState,
      resumeLessonId: resumeLessonId,
      onLessonSelected: _previewLessonSelected,
      onResumeLessonSelected: _previewLessonSelected,
      onPracticeSelected: complete ? _previewPracticeSelected : null,
      initialConnection: HomeConnectionState.connected,
    ),
    locale: locale,
  );
}

void _previewLessonSelected(String lessonId) {}
void _previewPracticeSelected() {}

@Preview(
  name: 'Home · first lesson · EN · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeFirstLessonEn320Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.zeroProgress(),
);

@Preview(
  name: 'Home · first lesson · EN · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeFirstLessonEn390Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.zeroProgress(),
);

@Preview(
  name: 'Home · first lesson · DE · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeFirstLessonDe320Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.zeroProgress(),
);

@Preview(
  name: 'Home · first lesson · DE · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeFirstLessonDe390Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.zeroProgress(),
);

@Preview(
  name: 'Home · next lesson · EN · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeNextLessonEn320Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.completedFirst(),
);

@Preview(
  name: 'Home · next lesson · EN · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeNextLessonEn390Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.completedFirst(),
);

@Preview(
  name: 'Home · next lesson · DE · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeNextLessonDe320Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.completedFirst(),
);

@Preview(
  name: 'Home · next lesson · DE · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeNextLessonDe390Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.completedFirst(),
);

@Preview(
  name: 'Home · resume · EN · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeResumeEn320Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.resume(),
  resumeLessonId: 'cafe',
);

@Preview(
  name: 'Home · resume · EN · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeResumeEn390Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.resume(),
  resumeLessonId: 'cafe',
);

@Preview(
  name: 'Home · resume · DE · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeResumeDe320Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.resume(),
  resumeLessonId: 'cafe',
);

@Preview(
  name: 'Home · resume · DE · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeResumeDe390Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.resume(),
  resumeLessonId: 'cafe',
);

@Preview(
  name: 'Home · complete · EN · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeCompleteEn320Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.courseComplete(),
  complete: true,
);

@Preview(
  name: 'Home · complete · EN · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeCompleteEn390Preview() => _homePreview(
  locale: const Locale('en'),
  courseState: const HomeCourseState.courseComplete(),
  complete: true,
);

@Preview(
  name: 'Home · complete · DE · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget homeCompleteDe320Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.courseComplete(),
  complete: true,
);

@Preview(
  name: 'Home · complete · DE · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget homeCompleteDe390Preview() => _homePreview(
  locale: const Locale('de'),
  courseState: const HomeCourseState.courseComplete(),
  complete: true,
);

Widget _homeStatePreview({
  required Locale locale,
  required HomeConnectionState state,
}) => wrapAppPreview(
  HomeScreen(
    displayName: 'Alexander von Deutschland',
    initialConnection: state,
  ),
  locale: locale,
);

@Preview(
  name: 'Home · loading · EN · 320dp',
  group: 'States',
  size: Size(320, 844),
)
Widget homeLoadingEn320Preview() => _homeStatePreview(
  locale: const Locale('en'),
  state: HomeConnectionState.checking,
);

@Preview(
  name: 'Home · loading · EN · 390dp',
  group: 'States',
  size: Size(390, 844),
)
Widget homeLoadingEn390Preview() => _homeStatePreview(
  locale: const Locale('en'),
  state: HomeConnectionState.checking,
);

@Preview(
  name: 'Home · loading · DE · 320dp',
  group: 'States',
  size: Size(320, 844),
)
Widget homeLoadingDe320Preview() => _homeStatePreview(
  locale: const Locale('de'),
  state: HomeConnectionState.checking,
);

@Preview(
  name: 'Home · loading · DE · 390dp',
  group: 'States',
  size: Size(390, 844),
)
Widget homeLoadingDe390Preview() => _homeStatePreview(
  locale: const Locale('de'),
  state: HomeConnectionState.checking,
);

@Preview(
  name: 'Home · offline · EN · 320dp',
  group: 'States',
  size: Size(320, 844),
)
Widget homeOfflineEn320Preview() => _homeStatePreview(
  locale: const Locale('en'),
  state: HomeConnectionState.disconnected,
);

@Preview(
  name: 'Home · offline · EN · 390dp',
  group: 'States',
  size: Size(390, 844),
)
Widget homeOfflineEn390Preview() => _homeStatePreview(
  locale: const Locale('en'),
  state: HomeConnectionState.disconnected,
);

@Preview(
  name: 'Home · offline · DE · 320dp',
  group: 'States',
  size: Size(320, 844),
)
Widget homeOfflineDe320Preview() => _homeStatePreview(
  locale: const Locale('de'),
  state: HomeConnectionState.disconnected,
);

@Preview(
  name: 'Home · offline · DE · 390dp',
  group: 'States',
  size: Size(390, 844),
)
Widget homeOfflineDe390Preview() => _homeStatePreview(
  locale: const Locale('de'),
  state: HomeConnectionState.disconnected,
);
