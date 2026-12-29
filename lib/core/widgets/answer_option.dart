import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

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
