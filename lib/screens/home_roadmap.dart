part of 'home_screen.dart';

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
