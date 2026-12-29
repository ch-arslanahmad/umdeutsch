import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

/// Inline vocabulary lookup with a visible focus and selected treatment.
class TappableWord extends StatefulWidget {
  const TappableWord({
    super.key,
    required this.label,
    this.onTap,
    this.tooltip,
    this.selected = false,
  });
  final String label;
  final Future<void> Function()? onTap;
  final String? tooltip;
  final bool selected;

  @override
  State<TappableWord> createState() => _TappableWordState();
}

class _TappableWordState extends State<TappableWord> {
  final _tooltipKey = GlobalKey<TooltipState>();
  final _focusNode = FocusNode();
  bool _glossVisible = false;

  void _dismiss() {
    if (!_glossVisible) return;
    _glossVisible = false;
    Tooltip.dismissAllToolTips();
  }

  Future<void> _tap() async {
    if (_glossVisible && widget.onTap != null) {
      _dismiss();
      await widget.onTap!();
      if (mounted) _focusNode.requestFocus();
    } else if (widget.tooltip != null) {
      _glossVisible = true;
      _tooltipKey.currentState?.ensureTooltipVisible();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    onTapOutside: (_) => _dismiss(),
    child: Tooltip(
      key: _tooltipKey,
      message: widget.tooltip ?? '',
      triggerMode: TooltipTriggerMode.manual,
      child: Semantics(
        button: true,
        label: widget.label,
        child: Material(
          color: widget.selected
              ? AppTheme.actionSecondaryHover
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            focusNode: _focusNode,
            onFocusChange: (focused) {
              if (!focused) _dismiss();
            },
            onTap: _tap,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    widget.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                      decorationColor: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

@Preview(
  name: 'Tappable word',
  group: 'Learning components',
  size: Size(180, 80),
)
Widget tappableWordPreview() => wrapAppPreview(
  Scaffold(
    body: Center(
      child: TappableWord(label: 'Straße', tooltip: 'street'),
    ),
  ),
  locale: const Locale('en'),
);
