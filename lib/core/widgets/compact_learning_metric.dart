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
    // Container adds its one-pixel border to padding; retain 16dp total.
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
            iconAsset == null
                ? Icon(icon, size: 24, color: AppTheme.textSecondary)
                : SvgPicture.asset(iconAsset!, width: 24, height: 24),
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
          value,
          style: AppTheme.displayStyle.copyWith(color: AppTheme.textPrimary),
        ),
      ],
    ),
  );
}

@Preview(
  name: 'Compact learning metric',
  group: 'Data display',
  size: Size(190, 182),
)
Widget compactLearningMetricPreview() => wrapAppPreview(
  const Scaffold(
    body: SingleChildScrollView(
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

@Preview(
  name: 'Profile activity metrics · DE · 320dp',
  group: 'Data display',
  size: Size(320, 176),
)
Widget profileActivityMetricsGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: CompactLearningMetric(
              icon: Icons.local_fire_department,
              label: 'Serie',
              value: '3 Tage',
              iconAsset: 'assets/illustrations/navigation/streak-fill.svg',
            ),
          ),
          Expanded(
            child: CompactLearningMetric(
              icon: Icons.edit,
              label: 'Wörter',
              value: '24',
              iconAsset: 'assets/illustrations/openmoji/pen-1f58a.svg',
            ),
          ),
        ],
      ),
    ),
  ),
  locale: const Locale('de'),
);
