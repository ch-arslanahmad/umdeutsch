import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/learner_top_bar.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/core/widgets/practice_activity_row.dart';
import 'package:umdeutsch/core/widgets/practice_review_card.dart';
import 'package:umdeutsch/core/widgets/screen_state_card.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/lesson/practice_catalog.dart';
import 'package:umdeutsch/preview_app.dart';
import 'package:umdeutsch/screens/lesson_screen.dart';

/// Main destination: practice the material learned in completed lessons.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.displayName,
    required this.streakCount,
    required this.experiencePoints,
    required this.completedLessonIds,
    required this.missedQuestionIds,
    required this.onDestinationSelected,
    required this.onStartActivity,
    this.onStreakPressed,
    this.previewConnection,
  });

  final String displayName;
  final int streakCount;
  final int experiencePoints;
  final Set<String> completedLessonIds;
  final Set<String> missedQuestionIds;
  final ValueChanged<MainDestination> onDestinationSelected;
  final ValueChanged<PracticeActivity> onStartActivity;
  final VoidCallback? onStreakPressed;

  /// Non-null only in widget previews; actual navigation checks real internet.
  final bool? previewConnection;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final _connection = InternetConnection();
  StreamSubscription<InternetStatus>? _subscription;
  late bool? _online = widget.previewConnection;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    if (widget.previewConnection == null) {
      _subscription = _connection.onStatusChange.listen((status) {
        if (!mounted) return;
        if (status == InternetStatus.disconnected) {
          setState(() => _online = false);
        } else if (_online == null) {
          setState(() => _online = true);
        }
      });
      _checkConnection();
    }
  }

  Future<void> _checkConnection() async {
    if (_retrying || widget.previewConnection != null) return;
    setState(() => _retrying = true);
    bool online;
    try {
      online = await _connection.hasInternetAccess;
    } catch (_) {
      online = false;
    }
    if (!mounted) return;
    setState(() {
      _online = online;
      _retrying = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  int _count(PracticeActivity activity) => PracticeCatalog.questionsFor(
    activity,
    widget.completedLessonIds,
    widget.missedQuestionIds,
  ).length;

  VoidCallback? _onStart(PracticeActivity activity, int count) =>
      _online == true && count > 0
      ? () => widget.onStartActivity(activity)
      : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_online == false) {
      return PageRecoveryView(
        title: l10n.homeOfflineTitle,
        description: l10n.homeOfflineDescription,
        icon: const IconData(0xe4f2, fontFamily: 'PhosphorRegular'),
        iconColor: AppTheme.feedbackWarningEdge,
        retryLabel: l10n.homeRetry,
        onRetry: _checkConnection,
        isRetrying: _retrying,
      );
    }
    final mixedCount = _count(PracticeActivity.mixed);
    final missedCount = _count(PracticeActivity.missed);
    return Scaffold(
      appBar: LearnerTopBar(
        displayName: widget.displayName,
        streakCount: widget.streakCount,
        experiencePoints: widget.experiencePoints,
        onStreakPressed: widget.onStreakPressed,
      ),
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.practice,
        onDestinationSelected: widget.onDestinationSelected,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.navigationPractice,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              if (mixedCount == 0)
                ScreenStateCard(
                  iconAsset: 'assets/illustrations/navigation/books.svg',
                  title: l10n.practiceFirstUseTitle,
                  description: l10n.practiceFirstUseDescription,
                  actionLabel: l10n.practiceGoHome,
                  onAction: () =>
                      widget.onDestinationSelected(MainDestination.home),
                )
              else ...[
                PracticeReviewCard(
                  questionCountLabel: l10n.practiceQuestionCount(mixedCount),
                  title: l10n.practiceMixedTitle,
                  description: l10n.practiceMixedDescription,
                  actionLabel: l10n.practiceStart,
                  onStart: _onStart(PracticeActivity.mixed, mixedCount),
                ),
                const SizedBox(height: 12),
                PracticeActivityRow(
                  icon: PracticeActivityRow.refreshIcon,
                  title: l10n.practiceMissedTitle,
                  description: missedCount == 0
                      ? l10n.practiceCaughtUp
                      : l10n.practiceMissedCount(missedCount),
                  onPressed: _onStart(PracticeActivity.missed, missedCount),
                ),
                PracticeActivityRow(
                  iconAsset: 'assets/illustrations/navigation/books.svg',
                  title: l10n.practiceVocabTitle,
                  description: l10n.practiceVocabDescription,
                  onPressed: _onStart(
                    PracticeActivity.vocabulary,
                    _count(PracticeActivity.vocabulary),
                  ),
                ),
                PracticeActivityRow(
                  icon: PracticeActivityRow.bookOpenIcon,
                  title: l10n.practiceReadGerman,
                  description: l10n.practiceAnswerEnglish,
                  onPressed: _onStart(
                    PracticeActivity.readGerman,
                    _count(PracticeActivity.readGerman),
                  ),
                ),
                PracticeActivityRow(
                  icon: PracticeActivityRow.bookOpenIcon,
                  title: l10n.practiceReadEnglish,
                  description: l10n.practiceAnswerGerman,
                  onPressed: _onStart(
                    PracticeActivity.readEnglish,
                    _count(PracticeActivity.readEnglish),
                  ),
                ),
                PracticeActivityRow(
                  icon: PracticeActivityRow.writingIcon,
                  title: l10n.practiceWriteGerman,
                  description: l10n.practiceWriteDescription,
                  onPressed: _onStart(
                    PracticeActivity.writeGerman,
                    _count(PracticeActivity.writeGerman),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Practice · EN · 390dp', group: 'Pages', size: Size(390, 844))
Widget practiceEnglishPreview() => _practicePreview(locale: const Locale('en'));

@Preview(name: 'Practice · DE · 320dp', group: 'Pages', size: Size(320, 844))
Widget practiceGermanPreview() => _practicePreview(locale: const Locale('de'));

@Preview(
  name: 'Practice · first use · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget practiceFirstUsePreview() => _practicePreview(
  locale: const Locale('en'),
  completed: const {},
  missed: const {},
);

@Preview(
  name: 'Practice · caught up · 390dp',
  group: 'Pages',
  size: Size(390, 844),
)
Widget practiceCaughtUpPreview() =>
    _practicePreview(locale: const Locale('en'), missed: const {});

@Preview(
  name: 'Practice · offline · DE · 320dp',
  group: 'Pages',
  size: Size(320, 844),
)
Widget practiceOfflinePreview() =>
    _practicePreview(locale: const Locale('de'), online: false);

Widget _practicePreview({
  required Locale locale,
  Set<String> completed = const {'hello', 'introduce-yourself', 'cafe'},
  Set<String> missed = const {'hello-reading', 'cafe-written'},
  bool online = true,
}) => wrapAppPreview(
  Builder(
    builder: (context) => PracticeScreen(
      displayName: 'Arslan',
      streakCount: completed.isEmpty ? 0 : 5,
      experiencePoints: completed.isEmpty ? 0 : 100,
      completedLessonIds: completed,
      missedQuestionIds: missed,
      onDestinationSelected: (_) {},
      onStreakPressed: () {},
      previewConnection: online,
      onStartActivity: (activity) {
        final questions = PracticeCatalog.questionsFor(
          activity,
          completed,
          missed,
        );
        if (questions.isEmpty) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (routeContext) => LessonScreen(
              lessonId: 'practice-${activity.name}',
              practiceQuestions: questions,
              preview: true,
              onClose: () => Navigator.of(routeContext).pop(),
              onComplete: (_) => Navigator.of(routeContext).pop(),
            ),
          ),
        );
      },
    ),
  ),
  locale: locale,
);
