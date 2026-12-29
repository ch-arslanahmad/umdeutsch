import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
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
        .whereType<WordBankItem>();

    void place(String id, [int? index]) {
      if (selectedIds.contains(id)) return;
      final next = [...selectedIds];
      next.insert(index?.clamp(0, next.length).toInt() ?? next.length, id);
      onSelectedIdsChanged(next);
    }

    void reorder(String id, int index) {
      final from = selectedIds.indexOf(id);
      if (from == -1 || from == index) return;
      final next = [...selectedIds];
      next.removeAt(from);
      next.insert(index.clamp(0, next.length), id);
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
            onAccept: (id) => place(id),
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
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var index = 0; index < selected.length; index++)
                    DragTarget<String>(
                      onAccept: (id) => reorder(id, index),
                      builder: (context, candidateData, rejectedData) =>
                          _draggableWordTile(
                            selected.elementAt(index),
                            onTap: () => remove(selectedIds[index]),
                            key: ValueKey(selectedIds[index]),
                          ),
                    ),
                  if (selectedIds.isEmpty)
                    SizedBox(
                      height: 44,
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
            onAccept: remove,
            builder: (context, candidateData, rejectedData) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in items)
                  if (selectedIds.contains(item.id))
                    _WordTile(item: item, disabled: true, onTap: null)
                  else
                    LongPressDraggable<String>(
                      data: item.id,
                      feedback: Material(
                        color: Colors.transparent,
                        child: _WordTile(item: item, onTap: null),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.35,
                        child: _WordTile(item: item, onTap: null),
                      ),
                      child: _WordTile(item: item, onTap: () => place(item.id)),
                    ),
              ],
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
            child: Text(
              item.word,
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                color: disabled ? AppTheme.textSecondary : AppTheme.textPrimary,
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
}) => LongPressDraggable<String>(
  key: key,
  data: item.id,
  feedback: Material(
    color: Colors.transparent,
    child: _WordTile(item: item, onTap: null),
  ),
  childWhenDragging: _WordTile(item: item, onTap: null, disabled: true),
  child: _WordTile(item: item, onTap: onTap),
);

class ListeningPrompt extends StatelessWidget {
  const ListeningPrompt({
    super.key,
    required this.prompt,
    required this.onTap,
    required this.label,
  });

  final String prompt;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppTheme.borderSubtle),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppTheme.actionHover,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.volume_up, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(prompt, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final height in const <double>[
                        10,
                        18,
                        13,
                        24,
                        15,
                        20,
                        11,
                        24,
                        15,
                        19,
                        10,
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Container(
                              height: height,
                              decoration: BoxDecoration(
                                color: AppTheme.progressGradientStart,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
    ),
  );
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

@Preview(name: 'Exercise controls', group: 'Components')
Widget exerciseControlsEnglishPreview() => wrapAppPreview(
  const _ExerciseControlsPreview(locale: Locale('en')),
  locale: const Locale('en'),
);

@Preview(name: 'Exercise controls - German', group: 'Components')
Widget exerciseControlsGermanPreview() => wrapAppPreview(
  const _ExerciseControlsPreview(locale: Locale('de')),
  locale: const Locale('de'),
);

class _ExerciseControlsPreview extends StatefulWidget {
  const _ExerciseControlsPreview({required this.locale});

  final Locale locale;

  @override
  State<_ExerciseControlsPreview> createState() =>
      _ExerciseControlsPreviewState();
}

class _ExerciseControlsPreviewState extends State<_ExerciseControlsPreview> {
  final _controller = TextEditingController();
  List<String> _selected = const ['ich'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SentenceWordBank(
            items: const [
              WordBankItem(id: 'ich', word: 'Ich'),
              WordBankItem(id: 'lerne', word: 'lerne'),
              WordBankItem(id: 'Deutsch', word: 'Deutsch'),
            ],
            selectedIds: _selected,
            label: widget.locale.languageCode == 'de'
                ? 'Dein Satz'
                : 'Your sentence',
            bankLabel: widget.locale.languageCode == 'de'
                ? 'Wortbank'
                : 'Word bank',
            emptyMessage: widget.locale.languageCode == 'de'
                ? 'Tippe auf ein Wort, um deinen Satz zu bilden'
                : 'Tap a word to build your sentence',
            undoLabel: widget.locale.languageCode == 'de'
                ? 'Zurücksetzen'
                : 'Undo',
            onSelectedIdsChanged: (ids) => setState(() => _selected = ids),
          ),
          const SizedBox(height: 20),
          ListeningPrompt(
            prompt: widget.locale.languageCode == 'de'
                ? 'Hören und wiederholen'
                : 'Listen and repeat',
            label: widget.locale.languageCode == 'de' ? 'Anhören' : 'Listen',
            onTap: () {},
          ),
          const SizedBox(height: 20),
          LabeledTextAnswerField(
            controller: _controller,
            label: widget.locale.languageCode == 'de'
                ? 'Deine Antwort'
                : 'Your answer',
            hint: widget.locale.languageCode == 'de'
                ? 'Hier eingeben'
                : 'Type here',
          ),
        ],
      ),
    ),
  );
}
