import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/progress_bar.dart';
import 'package:umdeutsch/preview_app.dart';

/// Shared lesson navigation and progress summary.
const _closeIcon = IconData(0xe4f6, fontFamily: 'PhosphorRegular');
const _correctIcon = IconData(0xe184, fontFamily: 'PhosphorRegular');
const _incorrectIcon = IconData(0xe4f8, fontFamily: 'PhosphorRegular');
const _almostIcon = IconData(0xe4e2, fontFamily: 'PhosphorRegular');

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
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            tooltip: 'Close lesson',
            icon: const Icon(_closeIcon),
          ),
          const SizedBox(width: 8),
          Expanded(child: ProgressBar(value: progress)),
          const SizedBox(width: 12),
          Text(count, style: Theme.of(context).textTheme.bodyMedium),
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

/// Reading passage presented on a white, bordered card.
class LessonPassage extends StatelessWidget {
  const LessonPassage({super.key, required this.child, this.title});
  final Widget child;
  final String? title;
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
          Text(title!, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
        ],
        child,
      ],
    ),
  );
}

/// Vocabulary term and definition in a white row.
class VocabularyRow extends StatelessWidget {
  const VocabularyRow({super.key, required this.word, required this.meaning});
  final String word;
  final String meaning;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.borderSubtle),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(word, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(meaning, style: Theme.of(context).textTheme.bodyMedium),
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
  });
  final ExerciseFeedbackState state;
  final String message;
  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (state) {
      ExerciseFeedbackState.correct => (const Color(0xFF187443), _correctIcon),
      ExerciseFeedbackState.incorrect => (
        const Color(0xFFB8382F),
        _incorrectIcon,
      ),
      ExerciseFeedbackState.almost => (AppTheme.feedbackWarning, _almostIcon),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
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
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: VocabularyRow(word: 'der Morgen', meaning: 'morning'),
    ),
  ),
  locale: const Locale('en'),
);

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
  size: Size(360, 100),
)
Widget exerciseFeedbackCorrectPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: ExerciseFeedback(
        state: ExerciseFeedbackState.correct,
        message: 'That is correct!',
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Exercise feedback · incorrect',
  group: 'Lesson',
  size: Size(360, 100),
)
Widget exerciseFeedbackIncorrectPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: ExerciseFeedback(
        state: ExerciseFeedbackState.incorrect,
        message: 'Try again.',
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Exercise feedback · almost',
  group: 'Lesson',
  size: Size(360, 100),
)
Widget exerciseFeedbackAlmostPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: ExerciseFeedback(
        state: ExerciseFeedbackState.almost,
        message: 'Almost there!',
      ),
    ),
  ),
  locale: const Locale('en'),
);
