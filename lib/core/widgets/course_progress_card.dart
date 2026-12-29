import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/progress_bar.dart';
import 'package:umdeutsch/preview_app.dart';

const _bookOpenIcon = IconData(0xe0e6, fontFamily: 'PhosphorRegular');

class CourseProgressCard extends StatelessWidget {
  const CourseProgressCard({
    super.key,
    required this.completed,
    required this.total,
    required this.label,
    required this.detail,
    this.iconAsset,
  });
  final int completed;
  final int total;
  final String label;
  final String detail;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0
        ? 0.0
        : (completed / total).clamp(0.0, 1.0).toDouble();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (iconAsset != null)
                SvgPicture.asset(iconAsset!, width: 24, height: 24)
              else
                const Icon(
                  _bookOpenIcon,
                  size: 24,
                  color: AppTheme.textSecondary,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${(ratio * 100).round()}%',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 8),
          ProgressBar(value: ratio),
          const SizedBox(height: 8),
          Text(
            detail,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 20 / 14,
            ),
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

@Preview(
  name: 'Course progress card · DE · 320dp',
  group: 'Data display',
  size: Size(320, 200),
)
Widget courseProgressCardGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: CourseProgressCard(
        completed: 3,
        total: 5,
        label: 'Kursfortschritt',
        detail: '3 von 5 Lektionen abgeschlossen',
      ),
    ),
  ),
  locale: const Locale('de'),
);
