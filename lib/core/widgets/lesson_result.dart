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
                              value: '+$xpEarned',
                              label: xpLabel,
                              detail: xpDetail,
                              backgroundColor: xpEarned > 0 && xpEarned < 10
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
                                backgroundColor: const Color(0xFFF1F3ED),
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

void _noop() {}
