import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

/// Entry card for a mixed round, with a count derived from available questions.
class PracticeReviewCard extends StatelessWidget {
  const PracticeReviewCard({
    super.key,
    required this.questionCountLabel,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onStart,
  });

  final String questionCountLabel;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
        spacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                questionCountLabel,
                style: text.bodySmall?.copyWith(
                  fontSize: 12,
                  height: 18 / 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ),
          Text(
            title,
            style: AppTheme.cardHeadingStyle.copyWith(
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            description,
            style: text.bodyMedium?.copyWith(
              fontSize: 14,
              height: 20 / 14,
              color: AppTheme.textSecondary,
            ),
          ),
          AppButton(buttonText: actionLabel, onPressed: onStart),
        ],
      ),
    );
  }
}

@Preview(
  name: 'Practice review card · EN · 390dp',
  group: 'Practice',
  size: Size(390, 230),
)
Widget practiceReviewCardEnglishPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: PracticeReviewCard(
        questionCountLabel: '4 questions',
        title: 'Mixed practice',
        description: 'Read, write, listen and build a sentence.',
        actionLabel: 'Start practice',
        onStart: _noop,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Practice review card · DE · 320dp',
  group: 'Practice',
  size: Size(320, 250),
)
Widget practiceReviewCardGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: PracticeReviewCard(
        questionCountLabel: '4 Aufgaben',
        title: 'Gemischte Übungen',
        description: 'Lesen, schreiben, hören und Sätze bilden.',
        actionLabel: 'Übung starten',
        onStart: _noop,
      ),
    ),
  ),
  locale: const Locale('de'),
);

void _noop() {}
