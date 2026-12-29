import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/progress_bar.dart';
import 'package:umdeutsch/preview_app.dart';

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

@Preview(name: 'Lesson header', group: 'Lesson', size: Size(400, 100))
Widget lessonHeaderPreview() => wrapAppPreview(
  Scaffold(
    body: LessonHeader(progress: .4, count: '4 / 10', onClose: () {}),
  ),
  locale: const Locale('en'),
);
