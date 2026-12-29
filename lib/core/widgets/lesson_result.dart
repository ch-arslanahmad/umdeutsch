import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

const _scoreIcon = IconData(0xe47c, fontFamily: 'PhosphorRegular');
const _xpIcon = IconData(0xe2de, fontFamily: 'PhosphorRegular');

/// Summary shown after the first pass through a lesson.
class LessonResult extends StatelessWidget {
  const LessonResult({
    super.key,
    required this.firstTryScore,
    required this.xpEarned,
    required this.scoreLabel,
    required this.xpLabel,
    required this.continueLabel,
    required this.onContinue,
    required this.heading,
    this.wasCorrected = false,
    this.lowXpThreshold = 5,
    required this.message,
  });

  final int firstTryScore;
  final int xpEarned;
  final String scoreLabel;
  final String xpLabel;
  final String continueLabel;
  final String heading;
  final String message;
  final VoidCallback onContinue;
  final bool wasCorrected;
  final int lowXpThreshold;

  String get _mascotAsset {
    if (firstTryScore == 100 && !wasCorrected) {
      return 'assets/branding/mascot-full-body-happy.svg';
    }
    if (firstTryScore <= 50) return 'assets/branding/mascot-full-body-sad.svg';
    return 'assets/branding/mascot-full-body-worried.svg';
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        _mascotAsset,
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        heading,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: _ResultMetric(
                              icon: _scoreIcon,
                              value: '$firstTryScore%',
                              label: scoreLabel,
                              backgroundColor: const Color(0xFFF1F3ED),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ResultMetric(
                              icon: _xpIcon,
                              value: '+$xpEarned',
                              label: xpLabel,
                              backgroundColor: xpEarned < lowXpThreshold
                                  ? const Color(0xFFFF8000)
                                  : const Color(0xFFFFD45A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppButton(buttonText: continueLabel, onPressed: onContinue),
          ],
        ),
      ),
    ),
  );
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.backgroundColor,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 104),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

@Preview(name: 'Lesson result · English', group: 'Lesson', size: Size(390, 844))
Widget lessonResultEnglishPreview() => wrapAppPreview(
  const LessonResult(
    firstTryScore: 90,
    xpEarned: 10,
    scoreLabel: 'First-try score',
    xpLabel: 'XP earned',
    continueLabel: 'Continue',
    heading: 'Lesson complete!',
    message: 'Great work. Keep building your German.',
    onContinue: _noop,
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Lesson result · Deutsch', group: 'Lesson', size: Size(320, 760))
Widget lessonResultGermanPreview() => wrapAppPreview(
  const LessonResult(
    firstTryScore: 90,
    xpEarned: 10,
    scoreLabel: 'Beim ersten Versuch',
    xpLabel: 'XP erhalten',
    continueLabel: 'Weiter',
    heading: 'Lektion abgeschlossen!',
    message: 'Gut gemacht. Lerne weiter Deutsch.',
    onContinue: _noop,
    wasCorrected: true,
  ),
  locale: const Locale('de'),
);

void _noop() {}
