import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
import 'package:umdeutsch/preview_app.dart';

const _arrowLeft = IconData(0xe058, fontFamily: 'PhosphorRegular');

/// A shared inner-page bar: one back action and a flexible localized title.
class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SettingsAppBar({
    super.key,
    required this.title,
    required this.backLabel,
    required this.onBack,
  });

  final String title;
  final String backLabel;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: Container(
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Row(
        spacing: 12,
        children: [
          AppIconButton(
            icon: _arrowLeft,
            variant: AppIconButtonVariant.flat,
            iconSize: 22,
            tooltip: backLabel,
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              title,
              style: AppTheme.sectionHeadingStyle.copyWith(
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

@Preview(
  name: 'Inner page bar · Settings · EN',
  group: 'Navigation',
  size: Size(390, 72),
)
Widget settingsAppBarEnglishPreview() => wrapAppPreview(
  Scaffold(
    appBar: SettingsAppBar(title: 'Settings', backLabel: 'Back', onBack: () {}),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Inner page bar · Settings · DE',
  group: 'Navigation',
  size: Size(320, 72),
)
Widget settingsAppBarGermanPreview() => wrapAppPreview(
  Scaffold(
    appBar: SettingsAppBar(
      title: 'Einstellungen',
      backLabel: 'Zurück',
      onBack: () {},
    ),
  ),
  locale: const Locale('de'),
);

/// Interface-label help opens on long press, pointer hover or keyboard focus.
/// A surrounding action keeps its normal tap and focus target.
class SettingsLabelHelp extends StatefulWidget {
  const SettingsLabelHelp({
    super.key,
    required this.translation,
    required this.child,
    this.focusable = true,
  });

  final String translation;
  final Widget child;
  final bool focusable;

  @override
  State<SettingsLabelHelp> createState() => _SettingsLabelHelpState();
}

class _SettingsLabelHelpState extends State<SettingsLabelHelp> {
  final _tooltipKey = GlobalKey<TooltipState>();

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: widget.focusable,
    skipTraversal: !widget.focusable,
    onFocusChange: (focused) {
      if (focused) {
        _tooltipKey.currentState?.ensureTooltipVisible();
      } else {
        Tooltip.dismissAllToolTips();
      }
    },
    child: Tooltip(
      key: _tooltipKey,
      message: widget.translation,
      triggerMode: TooltipTriggerMode.longPress,
      preferBelow: false,
      verticalOffset: 16,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.textPrimary,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(
        fontFamily: AppTheme.bodyFont,
        fontSize: 14,
        height: 20 / 14,
        color: Colors.white,
      ),
      child: widget.child,
    ),
  );
}
