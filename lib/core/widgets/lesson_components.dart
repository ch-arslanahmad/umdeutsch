import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
import 'package:umdeutsch/core/widgets/progress_bar.dart';
import 'package:umdeutsch/preview_app.dart';

const _speakerLow = IconData(
  0xe44c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);

/// Shared lesson navigation and progress summary.
class LessonHeader extends StatelessWidget {
  const LessonHeader({
    super.key,
    required this.progress,
    required this.count,
    required this.onClose,
  });

  final double progress;
  final String count;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: Container(
      height: 72,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            tooltip: 'Close lesson',
            icon: const Icon(Icons.close),
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              label: 'Lesson progress',
              value: '${(progress * 100).round()} percent',
              child: ProgressBar(value: progress),
            ),
          ),
          if (count.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              count,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Selectable answer row with a minimum 56-pixel target.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.enabled = true,
  });
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppTheme.surfaceRaised : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: selected ? AppTheme.textSecondary : AppTheme.borderSubtle,
        width: selected ? 2 : 1,
      ),
    ),
    child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
      ),
    ),
  );
}

/// Inline vocabulary lookup with a visible focus and selected treatment.
class TappableWord extends StatelessWidget {
  const TappableWord({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: selected ? AppTheme.actionSecondaryHover : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF124C42),
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted,
                  decorationColor: const Color(0xFF124C42),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Reading passage presented on a white, bordered card.
class LessonPassage extends StatelessWidget {
  const LessonPassage({
    super.key,
    required this.child,
    this.title,
    this.onAudio,
    this.audioLabel = 'Play audio',
  });
  final Widget child;
  final String? title;
  final VoidCallback? onAudio;
  final String audioLabel;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.borderSubtle),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  title!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (onAudio != null)
                AppIconButton(
                  icon: _speakerLow,
                  tooltip: audioLabel,
                  onPressed: onAudio,
                  isCircular: true,
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        child,
      ],
    ),
  );
}

/// Vocabulary term and definition in a white row.
class VocabularyRow extends StatelessWidget {
  const VocabularyRow({
    super.key,
    required this.word,
    required this.meaning,
    this.onAudio,
    this.audioLabel = 'Play pronunciation',
  });
  final String word;
  final String meaning;
  final VoidCallback? onAudio;
  final String audioLabel;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 64),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(word, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                meaning,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        AppIconButton(
          icon: _speakerLow,
          tooltip: audioLabel,
          onPressed: onAudio,
          isCircular: true,
        ),
      ],
    ),
  );
}

/// Grammar explanation grouped in a white card.
class GrammarBlock extends StatelessWidget {
  const GrammarBlock({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.borderSubtle),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

enum ExerciseFeedbackState { correct, incorrect, almost }

/// Compact feedback card for the three exercise outcome states.
class ExerciseFeedback extends StatelessWidget {
  const ExerciseFeedback({
    super.key,
    required this.state,
    required this.message,
    this.heading,
    this.actionLabel,
    this.onAction,
  });
  final ExerciseFeedbackState state;
  final String message;
  final String? heading;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final (tint, foreground) = switch (state) {
      ExerciseFeedbackState.correct => (
        const Color(0xFF187443),
        const Color(0xFF187443),
      ),
      ExerciseFeedbackState.incorrect => (
        const Color(0xFFB8382F),
        const Color(0xFFB8382F),
      ),
      ExerciseFeedbackState.almost => (
        AppTheme.feedbackWarning,
        AppTheme.feedbackWarningEdge,
      ),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                tint.withValues(alpha: 0.12),
                Colors.white,
              ),
              border: Border.all(color: AppTheme.borderSubtle),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading ?? _feedbackHeading(state),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'Manrope',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 24 / 20,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            SizedBox(
              height: 48,
              child: _FeedbackAction(
                state: state,
                label: actionLabel!,
                onPressed: onAction!,
              ),
            ),
        ],
      ),
    );
  }

  String _feedbackHeading(ExerciseFeedbackState value) => switch (value) {
    ExerciseFeedbackState.correct => 'Correct!',
    ExerciseFeedbackState.incorrect => 'Not quite',
    ExerciseFeedbackState.almost => 'Almost',
  };
}

class CourseProgressCard extends StatelessWidget {
  const CourseProgressCard({
    super.key,
    required this.completed,
    required this.total,
    required this.label,
    required this.detail,
    this.iconAsset = 'assets/illustrations/navigation/books.svg',
  });
  final int completed;
  final int total;
  final String label;
  final String detail;
  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : completed / total;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(iconAsset, width: 24, height: 24),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${(ratio * 100).round()}%',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: 32, height: 40 / 32),
          ),
          const SizedBox(height: 8),
          ProgressBar(value: ratio),
          const SizedBox(height: 8),
          Text(
            detail,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class CompactLearningMetric extends StatelessWidget {
  const CompactLearningMetric({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconAsset,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 112),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.borderSubtle),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            iconAsset == null
                ? Icon(icon, size: 22, color: AppTheme.textSecondary)
                : SvgPicture.asset(iconAsset!, width: 24, height: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 28 / 22,
          ),
        ),
      ],
    ),
  );
}

class _FeedbackAction extends StatelessWidget {
  const _FeedbackAction({
    required this.state,
    required this.label,
    required this.onPressed,
  });

  final ExerciseFeedbackState state;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (color, edge, foreground, edgeWidth) = switch (state) {
      ExerciseFeedbackState.correct => (
        Theme.of(context).colorScheme.primary,
        AppTheme.actionPressed,
        Colors.white,
        4.0,
      ),
      ExerciseFeedbackState.incorrect => (
        Theme.of(context).colorScheme.error,
        AppTheme.feedbackErrorEdge,
        Colors.white,
        2.0,
      ),
      ExerciseFeedbackState.almost => (
        AppTheme.feedbackWarning,
        AppTheme.feedbackWarningEdge,
        AppTheme.textPrimary,
        2.0,
      ),
    };

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          top: BorderSide(color: edge),
          left: BorderSide(color: edge),
          right: BorderSide(color: edge),
          bottom: BorderSide(color: edge, width: edgeWidth),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.only(bottom: edgeWidth - 1),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Lesson header', group: 'Lesson', size: Size(400, 100))
Widget lessonHeaderPreview() => wrapAppPreview(
  Scaffold(
    body: LessonHeader(progress: .4, count: '4 / 10', onClose: () {}),
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Answer option', group: 'Lesson', size: Size(360, 90))
Widget answerOptionPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: AnswerOption(label: 'Guten Morgen', onTap: null, selected: true),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Lesson passage', group: 'Lesson', size: Size(360, 180))
Widget lessonPassagePreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: LessonPassage(
        title: 'A short story',
        child: Text('Heute gehe ich in den Park.'),
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Vocabulary row', group: 'Lesson', size: Size(360, 100))
Widget vocabularyRowPreview() => wrapAppPreview(
  Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: VocabularyRow(
        word: 'der Morgen',
        meaning: 'morning',
        onAudio: _previewVocabularyAudio,
      ),
    ),
  ),
  locale: const Locale('en'),
);

void _previewVocabularyAudio() {}

@Preview(name: 'Grammar block', group: 'Lesson', size: Size(360, 160))
Widget grammarBlockPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: GrammarBlock(
        title: 'Word order',
        child: Text('The verb usually takes the second position.'),
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Exercise feedback · correct',
  group: 'Lesson',
  size: Size(360, 180),
)
Widget exerciseFeedbackCorrectPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: ExerciseFeedback(
        state: ExerciseFeedbackState.correct,
        message: 'That is correct!',
        actionLabel: 'Continue',
        onAction: _previewTap,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Exercise feedback · incorrect',
  group: 'Lesson',
  size: Size(360, 180),
)
Widget exerciseFeedbackIncorrectPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: ExerciseFeedback(
        state: ExerciseFeedbackState.incorrect,
        message: 'Try again.',
        actionLabel: 'Try again',
        onAction: _previewTap,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Exercise feedback · almost',
  group: 'Lesson',
  size: Size(360, 180),
)
Widget exerciseFeedbackAlmostPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: ExerciseFeedback(
        state: ExerciseFeedbackState.almost,
        message: 'Almost there!',
        actionLabel: 'Try again',
        onAction: _previewTap,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Tappable word',
  group: 'Learning components',
  size: Size(180, 80),
)
Widget tappableWordPreview() => wrapAppPreview(
  Scaffold(
    body: Center(
      child: TappableWord(label: 'Straße', onTap: _previewTap),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Course progress card',
  group: 'Data display',
  size: Size(390, 220),
)
Widget courseProgressCardPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: CourseProgressCard(
        completed: 3,
        total: 6,
        label: 'Course progress',
        detail: '3 of 6 lessons completed',
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Compact learning metric',
  group: 'Data display',
  size: Size(190, 150),
)
Widget compactLearningMetricPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: CompactLearningMetric(
        icon: Icons.local_fire_department,
        label: 'Current streak',
        value: '3 days',
        iconAsset: 'assets/illustrations/navigation/streak-fill.svg',
      ),
    ),
  ),
  locale: const Locale('en'),
);

void _previewTap() {}
