import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

@immutable
class WordBankItem {
  const WordBankItem({required this.id, required this.word});

  final String id;
  final String word;
}

class SentenceWordBank extends StatelessWidget {
  const SentenceWordBank({
    super.key,
    required this.items,
    required this.selectedIds,
    required this.onSelectedIdsChanged,
    required this.label,
    required this.bankLabel,
    required this.emptyMessage,
    required this.undoLabel,
  });

  final List<WordBankItem> items;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onSelectedIdsChanged;
  final String label;
  final String bankLabel;
  final String emptyMessage;
  final String undoLabel;

  @override
  Widget build(BuildContext context) {
    assert(items.map((item) => item.id).toSet().length == items.length);
    assert(selectedIds.toSet().length == selectedIds.length);
    final byId = {for (final item in items) item.id: item};
    final selected = selectedIds
        .map((id) => byId[id])
        .whereType<WordBankItem>()
        .toList();

    void place(String id, [int? slot]) {
      if (!byId.containsKey(id)) return;
      final next = [...selectedIds];
      final from = next.indexOf(id);
      var index = slot ?? next.length;
      if (from >= 0) {
        next.removeAt(from);
        if (from < index) index--;
        if (from == index) return;
      }
      next.insert(index, id);
      onSelectedIdsChanged(next);
    }

    void remove(String id) {
      if (!selectedIds.contains(id)) return;
      onSelectedIdsChanged([...selectedIds]..remove(id));
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          DragTarget<String>(
            onAcceptWithDetails: (details) => place(details.data),
            builder: (context, candidateData, rejectedData) => Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.borderSubtle),
                ),
                color: candidateData.isEmpty
                    ? Colors.transparent
                    : AppTheme.actionSecondaryHover,
              ),
              child: Wrap(
                runSpacing: 8,
                children: [
                  for (final (index, item) in selected.indexed)
                    Stack(
                      key: ValueKey(item.id),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _draggableWordTile(
                            item,
                            onTap: () => remove(item.id),
                          ),
                        ),
                        // Split each tile into before/after drop zones. Let taps
                        // and drag starts pass through to the tile underneath.
                        Positioned.fill(
                          child: Row(
                            children: [
                              for (final after in [false, true])
                                Expanded(
                                  child: DragTarget<String>(
                                    onAcceptWithDetails: (details) => place(
                                      details.data,
                                      index + (after ? 1 : 0),
                                    ),
                                    builder: (context, candidates, _) =>
                                        IgnorePointer(
                                          child: Align(
                                            alignment: after
                                                ? Alignment.centerRight
                                                : Alignment.centerLeft,
                                            child: Container(
                                              width: 3,
                                              color: candidates.isEmpty
                                                  ? Colors.transparent
                                                  : Theme.of(context)
                                                        .colorScheme
                                                        .primary,
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  if (selectedIds.isEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          emptyMessage,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            bankLabel,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          DragTarget<String>(
            onWillAcceptWithDetails: (details) =>
                selectedIds.contains(details.data),
            onAcceptWithDetails: (details) => remove(details.data),
            builder: (context, candidateData, rejectedData) => Container(
              width: double.infinity,
              color: candidateData.isEmpty
                  ? Colors.transparent
                  : AppTheme.actionSecondaryHover,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in items)
                    if (selectedIds.contains(item.id))
                      _WordTile(item: item, disabled: true, onTap: null)
                    else
                      _draggableWordTile(
                        item,
                        onTap: () => place(item.id),
                        key: ValueKey(item.id),
                      ),
                ],
              ),
            ),
          ),
          if (selectedIds.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => onSelectedIdsChanged(const []),
                icon: const Icon(Icons.undo, size: 18),
                label: Text(undoLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.item,
    required this.onTap,
    this.disabled = false,
  });

  final WordBankItem item;
  final bool disabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: !disabled,
    label: item.word,
    child: Material(
      color: disabled ? AppTheme.actionDisabled : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.borderSubtle),
      ),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                item.word,
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  color: disabled
                      ? AppTheme.textSecondary
                      : AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _draggableWordTile(
  WordBankItem item, {
  required VoidCallback onTap,
  Key? key,
}) => Draggable<String>(
  maxSimultaneousDrags: 1,
  key: key,
  data: item.id,
  feedback: Material(
    color: Colors.transparent,
    child: _WordTile(item: item, onTap: null),
  ),
  childWhenDragging: _WordTile(item: item, onTap: null, disabled: true),
  child: _WordTile(item: item, onTap: onTap),
);

class ListeningPrompt extends StatefulWidget {
  const ListeningPrompt({
    super.key,
    required this.prompt,
    required this.onTap,
    required this.label,
    required this.tapLabel,
    this.isPlaying = false,
  });

  final String prompt;
  final Future<void> Function() onTap;

  /// Accessible action name for replaying the listening sample.
  final String label;
  final String tapLabel;
  final bool isPlaying;

  @override
  State<ListeningPrompt> createState() => _ListeningPromptState();
}

class _ListeningPromptState extends State<ListeningPrompt> {
  bool _playing = false;

  Future<void> _play() async {
    if (_playing) return;
    setState(() => _playing = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _playing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 202,
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.borderSubtle),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Text(
          widget.prompt,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontFamily: 'Manrope',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 24 / 18,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/branding/mascot-full-body-listening.svg',
                width: 96,
                height: 112,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 12),
              Semantics(
                button: true,
                label: widget.label,
                child: SizedBox(
                  width: 104,
                  height: 48,
                  child: InkWell(
                    onTap: _play,
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SpeechWaveform(
                          isPlaying: widget.isPlaying || _playing,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.tapLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(fontSize: 12, height: 18 / 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SpeechWaveform extends StatefulWidget {
  const _SpeechWaveform({required this.isPlaying});

  final bool isPlaying;

  @override
  State<_SpeechWaveform> createState() => _SpeechWaveformState();
}

class _SpeechWaveformState extends State<_SpeechWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void didUpdateWidget(covariant _SpeechWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying && !MediaQuery.disableAnimationsOf(context)) {
        _animation.repeat(reverse: true);
      } else {
        _animation.stop();
      }
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const heights = <double>[6, 12, 18, 10, 22, 14, 8, 16, 5];
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < heights.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 3,
                height: widget.isPlaying
                    ? heights[i] *
                          (i.isEven
                              ? 0.65 + 0.35 * _animation.value
                              : 1 - 0.35 * _animation.value)
                    : heights[i],
                decoration: BoxDecoration(
                  color: widget.isPlaying
                      ? AppTheme.progressGradientStart
                      : const Color(0xFF71887E),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LabeledTextAnswerField extends StatelessWidget {
  const LabeledTextAnswerField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 4),
      TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: textInputAction,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFF1F3ED),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.borderSubtle),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.borderSubtle),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    ],
  );
}

@Preview(
  name: 'Sentence word bank · English',
  group: 'Components',
  size: Size(390, 272),
)
Widget sentenceWordBankEnglishPreview() => wrapAppPreview(
  const Scaffold(body: _WordBankPreview()),
  locale: const Locale('en'),
);

@Preview(
  name: 'Sentence word bank · German',
  group: 'Components',
  size: Size(320, 272),
)
Widget sentenceWordBankGermanPreview() => wrapAppPreview(
  const Scaffold(body: _WordBankPreview()),
  locale: const Locale('de'),
);

class _WordBankPreview extends StatefulWidget {
  const _WordBankPreview();

  @override
  State<_WordBankPreview> createState() => _WordBankPreviewState();
}

class _WordBankPreviewState extends State<_WordBankPreview> {
  List<String> _selected = const ['ich'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SentenceWordBank(
        items: const [
          WordBankItem(id: 'ich', word: 'Ich'),
          WordBankItem(id: 'lerne', word: 'lerne'),
          WordBankItem(id: 'Deutsch', word: 'Deutsch'),
        ],
        selectedIds: _selected,
        label: l10n.lessonYourSentence,
        bankLabel: l10n.lessonWordBankLabel,
        emptyMessage: l10n.lessonWordBankEmpty,
        undoLabel: l10n.lessonWordBankClear,
        onSelectedIdsChanged: (ids) => setState(() => _selected = ids),
      ),
    );
  }
}

@Preview(
  name: 'Listening prompt · English',
  group: 'Components',
  size: Size(390, 242),
)
Widget listeningPromptEnglishPreview() => wrapAppPreview(
  Scaffold(body: _listeningPreview(german: false)),
  locale: const Locale('en'),
);

@Preview(
  name: 'Listening prompt · German',
  group: 'Components',
  size: Size(320, 242),
)
Widget listeningPromptGermanPreview() => wrapAppPreview(
  Scaffold(body: _listeningPreview(german: true)),
  locale: const Locale('de'),
);

Widget _listeningPreview({required bool german}) => Padding(
  padding: const EdgeInsets.all(20),
  child: ListeningPrompt(
    prompt: german ? 'Höre dir die Reihenfolge an' : 'Listen to the order',
    label: german ? 'Anhören' : 'Listen',
    tapLabel: german ? 'Tippen' : 'Tap',
    onTap: () => Future<void>.delayed(const Duration(seconds: 2)),
  ),
);

@Preview(
  name: 'Text answer · English',
  group: 'Components',
  size: Size(390, 130),
)
Widget textAnswerEnglishPreview() => wrapAppPreview(
  const Scaffold(body: _TextAnswerPreview(german: false)),
  locale: const Locale('en'),
);

@Preview(
  name: 'Text answer · German',
  group: 'Components',
  size: Size(320, 130),
)
Widget textAnswerGermanPreview() => wrapAppPreview(
  const Scaffold(body: _TextAnswerPreview(german: true)),
  locale: const Locale('de'),
);

class _TextAnswerPreview extends StatefulWidget {
  const _TextAnswerPreview({required this.german});
  final bool german;

  @override
  State<_TextAnswerPreview> createState() => _TextAnswerPreviewState();
}

class _TextAnswerPreviewState extends State<_TextAnswerPreview> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: LabeledTextAnswerField(
      controller: _controller,
      label: widget.german ? 'Deine Antwort' : 'Your answer',
      hint: widget.german ? 'Hier eingeben' : 'Type here',
    ),
  );
}
