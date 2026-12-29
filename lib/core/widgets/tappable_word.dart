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
  final VoidCallback? onTap;
  final String? tooltip;
  final bool selected;

  @override
  State<TappableWord> createState() => _TappableWordState();
}

class _TappableWordState extends State<TappableWord> {
  final _tooltipKey = GlobalKey<TooltipState>();

  @override
  Widget build(BuildContext context) => Tooltip(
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
          onTap: () {
            if (widget.tooltip != null) {
              _tooltipKey.currentState?.ensureTooltipVisible();
            }
            widget.onTap?.call();
          },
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
                    color: const Color(0xFF124C42),
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.dotted,
                    decorationColor: const Color(0xFF124C42),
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
