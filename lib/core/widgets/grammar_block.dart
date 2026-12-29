import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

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
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontFamily: AppTheme.headingFont,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DefaultTextStyle.merge(
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTheme.textSecondary, height: 1.5),
          child: child,
        ),
      ],
    ),
  );
}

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
