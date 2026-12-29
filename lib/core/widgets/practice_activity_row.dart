import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

/// One Practice destination. A null callback is a genuinely disabled activity.
class PracticeActivityRow extends StatelessWidget {
  const PracticeActivityRow({
    super.key,
    this.icon,
    this.iconAsset,
    required this.title,
    required this.description,
    required this.onPressed,
  }) : assert((icon == null) != (iconAsset == null));

  final IconData? icon;
  final String? iconAsset;
  final String title;
  final String description;
  final VoidCallback? onPressed;

  static const refreshIcon = IconData(0xe094, fontFamily: 'PhosphorRegular');
  static const bookOpenIcon = IconData(0xe0e6, fontFamily: 'PhosphorRegular');
  static const writingIcon = IconData(0xe3b2, fontFamily: 'PhosphorRegular');
  static const _chevronRight = IconData(0xe13a, fontFamily: 'PhosphorRegular');

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              if (iconAsset != null)
                SvgPicture.asset(
                  iconAsset!,
                  width: 24,
                  height: 24,
                  excludeFromSemantics: true,
                )
              else
                Icon(icon, size: 24, color: AppTheme.textPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.cardHeadingStyle.copyWith(
                        color: enabled
                            ? AppTheme.textPrimary
                            : AppTheme.textMuted,
                      ),
                    ),
                    Text(
                      description,
                      style: text.bodyMedium?.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        color: enabled
                            ? AppTheme.textSecondary
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (enabled) ...[
                const SizedBox(width: 12),
                const Icon(
                  _chevronRight,
                  size: 24,
                  color: AppTheme.textPrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Practice activity row · EN · 390dp',
  group: 'Practice',
  size: Size(390, 108),
)
Widget practiceActivityRowEnglishPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: PracticeActivityRow(
        icon: PracticeActivityRow.refreshIcon,
        title: 'Missed questions',
        description: '2 to review',
        onPressed: _noop,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Practice activity row · caught up · DE · 320dp',
  group: 'Practice',
  size: Size(320, 108),
)
Widget practiceActivityRowGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: PracticeActivityRow(
        icon: PracticeActivityRow.refreshIcon,
        title: 'Fehler üben',
        description: 'Alles aufgeholt',
        onPressed: null,
      ),
    ),
  ),
  locale: const Locale('de'),
);

void _noop() {}
