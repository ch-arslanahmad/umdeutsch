part of 'home_screen.dart';

class _HomeCourseSummary extends StatelessWidget {
  const _HomeCourseSummary({
    required this.courseState,
    this.onLessonSelected,
    this.resumeLessonId,
    this.onResumeLessonSelected,
    this.onPracticeSelected,
  });

  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;
  final String? resumeLessonId;
  final ValueChanged<String>? onResumeLessonSelected;
  final VoidCallback? onPracticeSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final hasCurrent = courseState.lessons.any(
      (lesson) => lesson.status == HomeLessonStatus.current,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.homeGreeting,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          strings.homeJourneyTitle,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 2),
        Text('A1', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              strings.homeCourseProgress,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppTheme.textSecondary),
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
        ProgressBar(
          value: courseState.lessons.isEmpty
              ? 0
              : courseState.completedLessons / courseState.lessons.length,
        ),
        if (!hasCurrent) ...[
          const SizedBox(height: 12),
          _CourseCompleteMessage(
            strings: strings,
            onPracticeSelected: onPracticeSelected,
          ),
        ],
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
          resumeLessonId: resumeLessonId,
          onResumeLessonSelected: onResumeLessonSelected,
        ),
      ],
    );
  }
}
