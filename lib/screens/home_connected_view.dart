part of 'home_screen.dart';

class _ConnectedHome extends StatelessWidget {
  const _ConnectedHome({
    required this.displayName,
    required this.courseState,
    this.onLessonSelected,
    this.resumeLessonId,
    this.onResumeLessonSelected,
    this.onPracticeSelected,
    this.onDestinationSelected,
    this.onStreakPressed,
    this.streakCount = 0,
    this.experiencePoints = 0,
    this.learnedWordCount = 0,
  });

  final String displayName;
  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;
  final String? resumeLessonId;
  final ValueChanged<String>? onResumeLessonSelected;
  final VoidCallback? onPracticeSelected;
  final ValueChanged<MainDestination>? onDestinationSelected;
  final VoidCallback? onStreakPressed;
  final int streakCount;
  final int experiencePoints;
  final int learnedWordCount;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final name = displayName.trim().isEmpty
        ? strings.genericLearner
        : displayName.trim();

    return Scaffold(
      appBar: LearnerTopBar(
        displayName: name,
        streakCount: streakCount,
        experiencePoints: experiencePoints,
        onStreakPressed: onStreakPressed,
      ),
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.home,
        onDestinationSelected: onDestinationSelected,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: _HomeCourseSummary(
            courseState: courseState,
            onLessonSelected: onLessonSelected,
            resumeLessonId: resumeLessonId,
            onResumeLessonSelected: onResumeLessonSelected,
            onPracticeSelected: onPracticeSelected,
          ),
        ),
      ),
    );
  }
}
