import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

/// One two-tap lookup interaction for inline words and vocabulary rows.
/// The caller supplies the presentation, so list entries need no dotted cue.
class WordLookupTarget extends StatefulWidget {
  const WordLookupTarget({
    super.key,
    required this.child,
    required this.label,
    this.gloss,
    this.onLookup,
    this.selected = false,
    this.tooltipVerticalOffset = 28,
  });

  final Widget child;
  final String label;
  final String? gloss;
  final Future<void> Function()? onLookup;
  final bool selected;
  final double tooltipVerticalOffset;

  @override
  State<WordLookupTarget> createState() => _WordLookupTargetState();
}

class _WordLookupTargetState extends State<WordLookupTarget> {
  final _tooltipKey = GlobalKey<TooltipState>();
  final _focusNode = FocusNode();
  Timer? _glossTimer;
  bool _glossVisible = false;

  void _dismiss() {
    _glossTimer?.cancel();
    _glossTimer = null;
    if (!_glossVisible) return;
    _glossVisible = false;
    Tooltip.dismissAllToolTips();
  }

  Future<void> _tap() async {
    if (_glossVisible && widget.onLookup != null) {
      _dismiss();
      await widget.onLookup!();
      if (mounted) _focusNode.requestFocus();
    } else if (widget.gloss != null) {
      _glossVisible = true;
      _tooltipKey.currentState?.ensureTooltipVisible();
      _glossTimer?.cancel();
      _glossTimer = Timer(const Duration(seconds: 3), _dismiss);
    }
  }

  @override
  void didUpdateWidget(covariant WordLookupTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label || oldWidget.gloss != widget.gloss) {
      _dismiss();
    }
  }

  @override
  void dispose() {
    _glossTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    onTapOutside: (_) => _dismiss(),
    child: Tooltip(
      key: _tooltipKey,
      message: widget.gloss ?? '',
      triggerMode: TooltipTriggerMode.manual,
      preferBelow: false,
      verticalOffset: widget.tooltipVerticalOffset,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.textPrimary,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: Colors.white,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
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
            onTap: widget.gloss == null ? null : _tap,
            borderRadius: BorderRadius.circular(8),
            focusColor: AppTheme.actionSecondaryHover,
            hoverColor: AppTheme.actionSecondaryHover,
            highlightColor: AppTheme.actionSecondaryPressed,
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// Inline vocabulary lookup with a visible focus and selected treatment.
class TappableWord extends StatelessWidget {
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
  Widget build(BuildContext context) => WordLookupTarget(
    label: label,
    gloss: tooltip,
    onLookup: onTap,
    selected: selected,
    tooltipVerticalOffset: 16,
    // Inline text follows the 28 dp reading rhythm. The row/chip targets
    // remain independently sized; enlarging each inline word to a full-height
    // button would make ordinary reading unnecessarily sparse.
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppTheme.actionLink,
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          decoration: TextDecoration.underline,
          decorationStyle: TextDecorationStyle.dotted,
          decorationColor: AppTheme.actionLink,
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
