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
    required this.emptyMessage,
    required this.undoLabel,
    required this.moveLeftLabel,
    required this.moveRightLabel,
  });

  final List<WordBankItem> items;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onSelectedIdsChanged;
  final String label;
  final String emptyMessage;
  final String undoLabel;
  final String moveLeftLabel;
  final String moveRightLabel;

  @override
  Widget build(BuildContext context) {
    assert(items.map((item) => item.id).toSet().length == items.length);
    assert(selectedIds.toSet().length == selectedIds.length);
    final byId = {for (final item in items) item.id: item};
    final selected = selectedIds
        .map((id) => byId[id])
        .whereType<WordBankItem>()
        .toList(growable: false);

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
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var index = 0; index < selected.length; index++)
                _WordTile(
                  item: selected.elementAt(index),
                  selected: true,
                  onTap: () =>
                      onSelectedIdsChanged([...selectedIds]..removeAt(index)),
                  moveLeftLabel: moveLeftLabel,
                  moveRightLabel: moveRightLabel,
                  onMoveLeft: index == 0
                      ? null
                      : () {
                          final next = [...selectedIds];
                          final id = next.removeAt(index);
                          next.insert(index - 1, id);
                          onSelectedIdsChanged(next);
                        },
                  onMoveRight: index == selectedIds.length - 1
                      ? null
                      : () {
                          final next = [...selectedIds];
                          final id = next.removeAt(index);
                          next.insert(index + 1, id);
                          onSelectedIdsChanged(next);
                        },
                ),
              if (selectedIds.isEmpty)
                Text(
                  emptyMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                if (!selectedIds.contains(item.id))
                  _WordTile(
                    item: item,
                    selected: false,
                    moveLeftLabel: moveLeftLabel,
                    moveRightLabel: moveRightLabel,
                    onTap: () =>
                        onSelectedIdsChanged([...selectedIds, item.id]),
                  ),
            ],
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
    required this.selected,
    required this.onTap,
    this.onMoveLeft,
    this.onMoveRight,
    required this.moveLeftLabel,
    required this.moveRightLabel,
  });

  final WordBankItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onMoveLeft;
  final VoidCallback? onMoveRight;
  final String moveLeftLabel;
  final String moveRightLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: item.word,
    child: Material(
      color: selected ? AppTheme.accentReward : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppTheme.textSecondary : AppTheme.borderSubtle,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.word,
                  style: const TextStyle(fontSize: 16, height: 20 / 16),
                ),
                if (selected) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: moveLeftLabel,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: onMoveLeft,
                    icon: const Icon(Icons.chevron_left, size: 16),
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    tooltip: moveRightLabel,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: onMoveRight,
                    icon: const Icon(Icons.chevron_right, size: 16),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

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
            emptyMessage: widget.locale.languageCode == 'de'
                ? 'Tippe auf ein Wort, um deinen Satz zu bilden'
                : 'Tap a word to build your sentence',
            undoLabel: widget.locale.languageCode == 'de'
                ? 'Zurücksetzen'
                : 'Undo',
            moveLeftLabel: widget.locale.languageCode == 'de'
                ? 'Nach links'
                : 'Move left',
            moveRightLabel: widget.locale.languageCode == 'de'
                ? 'Nach rechts'
                : 'Move right',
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
