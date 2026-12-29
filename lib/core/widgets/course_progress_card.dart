import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/progress_bar.dart';
import 'package:umdeutsch/preview_app.dart';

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
