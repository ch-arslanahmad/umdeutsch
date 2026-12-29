import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

class CompactLearningMetric extends StatelessWidget {
  const CompactLearningMetric({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconAsset,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 112),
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
            iconAsset == null
                ? Icon(icon, size: 22, color: AppTheme.textSecondary)
                : SvgPicture.asset(iconAsset!, width: 24, height: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 28 / 22,
          ),
        ),
      ],
    ),
  );
}

@Preview(
  name: 'Compact learning metric',
  group: 'Data display',
  size: Size(190, 150),
)
Widget compactLearningMetricPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: CompactLearningMetric(
        icon: Icons.local_fire_department,
        label: 'Current streak',
        value: '3 days',
        iconAsset: 'assets/illustrations/navigation/streak-fill.svg',
      ),
    ),
  ),
  locale: const Locale('en'),
);
