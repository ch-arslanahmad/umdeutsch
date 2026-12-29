import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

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
              child: AppButton(
                buttonText: actionLabel!,
                onPressed: onAction!,
                variant: switch (state) {
                  ExerciseFeedbackState.correct => AppButtonVariant.primary,
                  ExerciseFeedbackState.incorrect => AppButtonVariant.critical,
                  ExerciseFeedbackState.almost => AppButtonVariant.warning,
                },
                edgeDepth: state == ExerciseFeedbackState.correct ? 4 : 2,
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

void _previewTap() {}
