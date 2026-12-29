import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

enum AnswerOptionResult { none, correct, incorrect }

/// Tactile, selectable answer with a radio indicator or checked result.
class AnswerOption extends StatefulWidget {
  const AnswerOption({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.enabled = true,
    this.result = AnswerOptionResult.none,
  });
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;
  final AnswerOptionResult result;

  @override
  State<AnswerOption> createState() => _AnswerOptionState();
}

class _AnswerOptionState extends State<AnswerOption> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final checked = widget.result != AnswerOptionResult.none;
    final active = widget.enabled && widget.onTap != null && !checked;
    final pressed = active && _pressed;
    final color = switch (widget.result) {
      AnswerOptionResult.correct => const Color(0xFF187443),
      AnswerOptionResult.incorrect => const Color(0xFFB8382F),
      AnswerOptionResult.none =>
        widget.selected ? AppTheme.accentReward : Colors.white,
    };
    final edge = switch (widget.result) {
      AnswerOptionResult.correct => AppTheme.actionPressed,
      AnswerOptionResult.incorrect => AppTheme.feedbackErrorEdge,
      AnswerOptionResult.none =>
        widget.selected
            ? AppTheme.textSecondary
            : Theme.of(context).colorScheme.outline,
    };
    final foreground = checked ? Colors.white : AppTheme.textPrimary;
    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: active,
      child: Material(
        color: edge,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: active ? widget.onTap : null,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          borderRadius: BorderRadius.circular(12),
          focusColor: AppTheme.actionPressed.withValues(alpha: .2),
          splashColor: AppTheme.actionOverlay.withValues(alpha: .35),
          overlayColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? AppTheme.actionOverlay.withValues(alpha: .2)
                : null,
          ),
          child: Padding(
            // Keep the full hit target and surrounding answers stationary.
            padding: EdgeInsets.only(
              top: pressed ? 3 : 0,
              bottom: pressed ? 1 : 4,
            ),
            child: Ink(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: edge),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.label,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (checked)
                        Icon(
                          widget.result == AnswerOptionResult.correct
                              ? Icons.check
                              : Icons.close,
                          color: foreground,
                          size: 22,
                        )
                      else
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.textSecondary,
                              width: 2,
                            ),
                          ),
                          child: widget.selected
                              ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.textSecondary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Answer option · selection',
  group: 'Lesson',
  size: Size(360, 176),
)
Widget answerOptionPreview() {
  var selected = 0;
  return wrapAppPreview(
    Scaffold(
      body: StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 8,
            children: [
              for (final (index, label) in [
                'Guten Morgen',
                'Guten Abend',
              ].indexed)
                AnswerOption(
                  label: label,
                  selected: selected == index,
                  onTap: () => setState(() => selected = index),
                ),
            ],
          ),
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Answer option · correct', group: 'Lesson', size: Size(360, 100))
Widget answerOptionCorrectPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: AnswerOption(
        label: 'Guten Morgen',
        onTap: null,
        result: AnswerOptionResult.correct,
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Answer option · incorrect',
  group: 'Lesson',
  size: Size(360, 100),
)
Widget answerOptionIncorrectPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: AnswerOption(
        label: 'Guten Morgen',
        onTap: null,
        result: AnswerOptionResult.incorrect,
      ),
    ),
  ),
  locale: const Locale('en'),
);
