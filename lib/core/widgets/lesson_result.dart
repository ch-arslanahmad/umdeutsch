import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

/// Summary shown after the first pass through a lesson.
class LessonResult extends StatelessWidget {
  const LessonResult({
    super.key,
    required this.firstTryScore,
    required this.xpEarned,
    this.reviewedCount,
    this.reviewedLabel,
    this.reviewedDetail,
    required this.scoreLabel,
    required this.scoreDetail,
    required this.xpLabel,
    required this.xpDetail,
    required this.continueLabel,
    required this.onContinue,
    required this.heading,
    required this.message,
  });

  final int? firstTryScore;
  final int xpEarned;

  /// Practice uses the reward tile for reviewed questions, never XP.
  final int? reviewedCount;
  final String? reviewedLabel;
  final String? reviewedDetail;
  final String scoreLabel;
  final String scoreDetail;
  final String xpLabel;
  final String xpDetail;
  final String continueLabel;
  final String heading;
  final String message;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppTheme.surfaceBase,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Column(
                        children: [
                          SvgPicture.asset(
                            firstTryScore == null
                                ? 'assets/branding/mascot-full-body.svg'
                                : firstTryScore == 100
                                ? 'assets/branding/mascot-full-body-happy.svg'
                                : firstTryScore! >= 50
                                ? 'assets/branding/mascot-full-body-worried.svg'
                                : 'assets/branding/mascot-full-body-sad.svg',
                            height: 120,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 12),
                          Column(
                            children: [
                              Text(
                                heading,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                message,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _ResultMetric(
                              value: reviewedCount != null
                                  ? '$reviewedCount'
                                  : '+$xpEarned',
                              label: reviewedLabel ?? xpLabel,
                              detail: reviewedDetail ?? xpDetail,
                              backgroundColor:
                                  reviewedCount == null &&
                                      xpEarned > 0 &&
                                      xpEarned < 10
                                  ? AppTheme.feedbackWarning
                                  : AppTheme.accentReward,
                              textColor: AppTheme.textPrimary,
                              labelColor: AppTheme.textPrimary,
                            ),
                          ),
                          if (firstTryScore != null) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ResultMetric(
                                value: '$firstTryScore%',
                                label: scoreLabel,
                                detail: scoreDetail,
                                backgroundColor: AppTheme.surfaceSunken,
                                textColor: AppTheme.textPrimary,
                                labelColor: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(),
                    AppButton(buttonText: continueLabel, onPressed: onContinue),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.value,
    required this.label,
    required this.detail,
    required this.backgroundColor,
    required this.textColor,
    required this.labelColor,
  });

  final String value;
  final String label;
  final String detail;
  final Color backgroundColor;
  final Color textColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w600,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontSize: 28, height: 36 / 28, color: textColor),
        ),
        const SizedBox(height: 4),
        Text(
          detail,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(fontSize: 14, height: 20 / 14, color: labelColor),
        ),
      ],
    ),
  );
}

@Preview(name: 'Lesson result · English', group: 'Lesson', size: Size(390, 640))
Widget lessonResultEnglishPreview() => wrapAppPreview(
  const Scaffold(
    body: LessonResult(
      firstTryScore: 100,
      xpEarned: 20,
      scoreLabel: 'First-try score',
      scoreDetail: '4 / 4 correct',
      xpLabel: 'XP earned',
      xpDetail: 'This lesson',
      continueLabel: 'Continue',
      heading: 'Lesson complete',
      message: 'All answers correct.',
      onContinue: _noop,
    ),
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Lesson result · Deutsch', group: 'Lesson', size: Size(320, 640))
Widget lessonResultGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: LessonResult(
      firstTryScore: 80,
      xpEarned: 10,
      scoreLabel: 'Erster Versuch',
      scoreDetail: '4 / 5 richtig',
      xpLabel: 'XP erhalten',
      xpDetail: 'Diese Lektion',
      continueLabel: 'Weiter',
      heading: 'Lektion abgeschlossen!',
      message: 'Gut gemacht. Lerne weiter Deutsch.',
      onContinue: _noop,
    ),
  ),
  locale: const Locale('de'),
);

@Preview(
  name: 'Practice result · EN · 390dp',
  group: 'Practice',
  size: Size(390, 844),
)
Widget practiceResultEnglishPreview() => wrapAppPreview(
  const Scaffold(
    body: LessonResult(
      firstTryScore: 75,
      xpEarned: 0,
      reviewedCount: 4,
      reviewedLabel: 'Reviewed',
      reviewedDetail: 'Questions',
      scoreLabel: 'First try',
      scoreDetail: '3 / 4 correct',
      xpLabel: '',
      xpDetail: '',
      continueLabel: 'Continue',
      heading: 'Practice complete',
      message: 'All mistakes corrected.',
      onContinue: _noop,
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Practice result · DE · 320dp',
  group: 'Practice',
  size: Size(320, 844),
)
Widget practiceResultGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: LessonResult(
      firstTryScore: 75,
      xpEarned: 0,
      reviewedCount: 4,
      reviewedLabel: 'Bearbeitet',
      reviewedDetail: 'Aufgaben',
      scoreLabel: 'Erster Versuch',
      scoreDetail: '3 / 4 richtig',
      xpLabel: '',
      xpDetail: '',
      continueLabel: 'Weiter',
      heading: 'Übung abgeschlossen',
      message: 'Alle Fehler korrigiert.',
      onContinue: _noop,
    ),
  ),
  locale: const Locale('de'),
);

@Preview(
  name: 'Practice result · all skipped · EN',
  group: 'Practice',
  size: Size(320, 844),
)
Widget practiceResultSkippedPreview() => wrapAppPreview(
  const Scaffold(
    body: LessonResult(
      firstTryScore: null,
      xpEarned: 0,
      reviewedCount: 0,
      reviewedLabel: 'Reviewed',
      reviewedDetail: 'Questions',
      scoreLabel: 'First try',
      scoreDetail: '',
      xpLabel: '',
      xpDetail: '',
      continueLabel: 'Continue',
      heading: 'Practice complete',
      message: 'No questions were scored. One listening task was skipped and not scored.',
      onContinue: _noop,
    ),
  ),
  locale: const Locale('en'),
);

void _noop() {}
