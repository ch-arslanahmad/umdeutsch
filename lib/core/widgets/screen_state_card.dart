import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

/// Compact contextual state (first use, no search matches or local recovery).
/// Use PageRecoveryView when the whole screen is blocked, e.g. no internet.
class ScreenStateCard extends StatelessWidget {
  const ScreenStateCard({
    super.key,
    this.icon,
    this.iconAsset,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.iconColor,
    this.actionVariant = AppButtonVariant.primary,
    this.isLoading = false,
  }) : assert((icon == null) != (iconAsset == null)),
       assert(actionLabel != null || onAction == null);

  final IconData? icon;
  final String? iconAsset;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;
  final AppButtonVariant actionVariant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final critical = actionVariant == AppButtonVariant.critical;
    final headingColor = critical
        ? theme.colorScheme.error
        : AppTheme.textPrimary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.borderSubtle),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              if (iconAsset != null)
                SvgPicture.asset(
                  iconAsset!,
                  width: 24,
                  height: 24,
                  excludeFromSemantics: true,
                )
              else
                Icon(
                  icon,
                  size: 24,
                  color:
                      iconColor ??
                      (critical ? headingColor : AppTheme.textSecondary),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.feedbackHeadingStyle.copyWith(
                    color: headingColor,
                  ),
                ),
              ),
            ],
          ),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 20 / 14,
              color: critical ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
          if (actionLabel != null)
            AppButton(
              buttonText: actionLabel!,
              onPressed: onAction,
              isLoading: isLoading,
              variant: actionVariant,
              edgeDepth: critical ? 2 : 4,
            ),
        ],
      ),
    );
  }
}

@Preview(
  name: 'Screen state · first use · EN',
  group: 'Feedback',
  size: Size(390, 200),
)
Widget screenStateFirstUsePreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: ScreenStateCard(
        iconAsset: 'assets/illustrations/navigation/books.svg',
        title: 'Ready to practise?',
        description: 'Finish your first lesson to unlock review.',
        actionLabel: 'Go to Home',
        onAction: _noop,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Screen state · no matches · EN',
  group: 'Feedback',
  size: Size(320, 220),
)
Widget screenStateNoMatchesPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: ScreenStateCard(
        icon: IconData(0xe30c, fontFamily: 'PhosphorRegular'),
        title: 'No matching words',
        description: 'Try a different German or English word.',
        actionLabel: 'Clear search',
        actionVariant: AppButtonVariant.secondary,
        onAction: _noop,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Screen state · critical · DE',
  group: 'Feedback',
  size: Size(320, 260),
)
Widget screenStateCriticalPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: ScreenStateCard(
        icon: IconData(0xe4e2, fontFamily: 'PhosphorRegular'),
        title: 'Wörter konnten nicht geladen werden',
        description: 'Versuche erneut, deine gelernten Wörter zu laden.',
        actionLabel: 'Erneut versuchen',
        actionVariant: AppButtonVariant.critical,
        onAction: _noop,
      ),
    ),
  ),
  locale: const Locale('de'),
);

void _noop() {}
