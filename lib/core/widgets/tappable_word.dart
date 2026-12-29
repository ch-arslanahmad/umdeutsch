import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

/// Inline vocabulary lookup with a visible focus and selected treatment.
class TappableWord extends StatelessWidget {
  const TappableWord({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: selected ? AppTheme.actionSecondaryHover : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Center(
              child: Text(
                label,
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
      child: TappableWord(label: 'Straße', onTap: _previewTap),
    ),
  ),
  locale: const Locale('en'),
);

void _previewTap() {}
