part of 'home_screen.dart';

const _checkIcon = IconData(
  0xe182,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _lockIcon = IconData(
  0xe308,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _playIcon = IconData(
  0xe3d0,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _replayIcon = IconData(
  0xe038,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);

class _HomeRoadmap extends StatelessWidget {
  const _HomeRoadmap({
    required this.courseState,
    this.onLessonSelected,
    this.resumeLessonId,
    this.onResumeLessonSelected,
  });

  final HomeCourseState courseState;
  final ValueChanged<String>? onLessonSelected;
  final String? resumeLessonId;
  final ValueChanged<String>? onResumeLessonSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Stack(
      children: [
        if (courseState.lessons.length > 1)
          Positioned(
            left: 17,
            top: 18,
            bottom: 18,
            child: Container(width: 2, color: AppTheme.borderSubtle),
          ),
        Column(
          children: [
            for (var index = 0; index < courseState.lessons.length; index++)
              _HomeLessonRow(
                lesson: courseState.lessons[index],
                lessonNumber: index + 1,
                strings: strings,
                onLessonSelected: onLessonSelected,
                isResuming: courseState.lessons[index].id == resumeLessonId,
                onResume: onResumeLessonSelected,
              ),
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
    this.isResuming = false,
    this.onResume,
  });

  final HomeLessonState lesson;
  final int lessonNumber;
  final AppLocalizations strings;
  final ValueChanged<String>? onLessonSelected;
  final bool isResuming;
  final ValueChanged<String>? onResume;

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
                    isResuming: isResuming,
                    onPressed: isResuming
                        ? (onResume == null ? null : () => onResume!(lesson.id))
                        : (onLessonSelected == null
                              ? null
                              : () => onLessonSelected!(lesson.id)),
                    strings: strings,
                  )
                : _FinishedOrLockedLesson(
                    title: _title(),
                    lessonNumber: lessonNumber,
                    status: lesson.status,
                    strings: strings,
                    onReplay:
                        lesson.status == HomeLessonStatus.completed &&
                            onLessonSelected != null
                        ? () => onLessonSelected!(lesson.id)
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
          color: AppTheme.feedbackWarning,
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(color: AppTheme.textPrimary),
          ),
        ),
        child: Center(
          child: Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: AppTheme.accentReward,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      HomeLessonStatus.completed => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(_checkIcon, color: Colors.white, size: 22),
      ),
      HomeLessonStatus.locked => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.surfaceBase,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Icon(
          _lockIcon,
          color: Theme.of(context).colorScheme.outline,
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
    required this.isResuming,
    required this.strings,
  });

  final String title;
  final String goal;
  final int lessonNumber;
  final VoidCallback? onPressed;
  final bool isResuming;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 165),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: AppTheme.borderSubtle),
          right: BorderSide(color: AppTheme.borderSubtle),
          top: BorderSide(color: AppTheme.borderSubtle),
          bottom: BorderSide(color: AppTheme.borderSubtle, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isResuming
                ? strings.homeLessonInProgress(lessonNumber)
                : strings.homeLessonUpNext(lessonNumber),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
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
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 20 / 14,
            ),
          ),
          const SizedBox(height: 8),
          AppButton(
            buttonText: isResuming
                ? strings.homeResumeLesson
                : strings.homeStartLesson,
            leadingIcon: _playIcon,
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
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                  ),
                ),
                Text(
                  isCompleted
                      ? strings.homeLessonCompleted(lessonNumber)
                      : strings.homeLessonLocked(lessonNumber),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
          if (isCompleted)
            AppIconButton(
              icon: _replayIcon,
              variant: AppIconButtonVariant.flat,
              tooltip: strings.homeReplayLesson,
              onPressed: onReplay,
              size: 44,
              iconSize: 22,
              isCircular: true,
              outlined: true,
            ),
        ],
      ),
    );
  }
}

class _CourseCompleteMessage extends StatelessWidget {
  const _CourseCompleteMessage({
    required this.strings,
    this.onPracticeSelected,
  });

  final AppLocalizations strings;
  final VoidCallback? onPracticeSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 170),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.homeCourseCompleteTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 24 / 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.homeCourseComplete,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 20 / 14,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            buttonText: strings.homePractice,
            onPressed: onPracticeSelected,
          ),
        ],
      ),
    );
  }
}
