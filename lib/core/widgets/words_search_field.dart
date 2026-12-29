import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

/// Search variant of the compact text field; query and clearing belong to Words.
class WordsSearchField extends StatefulWidget {
  const WordsSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<WordsSearchField> createState() => _WordsSearchFieldState();
}

class _WordsSearchFieldState extends State<WordsSearchField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  void _focusChanged() => setState(() {});

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final edge = _focus.hasFocus ? colors.primary : colors.outline;
    final side = BorderSide(color: edge, width: _focus.hasFocus ? 2 : 1);

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSunken,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(8),
          bottom: Radius.circular(4),
        ),
        border: Border(
          top: side,
          left: side,
          right: side,
          bottom: BorderSide(color: edge, width: 2),
        ),
      ),
      child: TextField(
        focusNode: _focus,
        controller: widget.controller,
        enabled: widget.enabled,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.none,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          hintText: widget.hint,
          hintStyle: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTheme.textMuted),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Vocabulary search · English',
  group: 'Components',
  size: Size(390, 88),
)
Widget wordsSearchFieldEnglishPreview() => wrapAppPreview(
  const Scaffold(body: _WordsSearchPreview(german: false)),
  locale: const Locale('en'),
);

@Preview(
  name: 'Vocabulary search · German',
  group: 'Components',
  size: Size(320, 88),
)
Widget wordsSearchFieldGermanPreview() => wrapAppPreview(
  const Scaffold(body: _WordsSearchPreview(german: true)),
  locale: const Locale('de'),
);

class _WordsSearchPreview extends StatefulWidget {
  const _WordsSearchPreview({required this.german});
  final bool german;

  @override
  State<_WordsSearchPreview> createState() => _WordsSearchPreviewState();
}

class _WordsSearchPreviewState extends State<_WordsSearchPreview> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: WordsSearchField(
      controller: _controller,
      hint: widget.german
          ? 'Deutsch oder Englisch suchen'
          : 'Search German or English',
      onChanged: (_) {},
    ),
  );
}
