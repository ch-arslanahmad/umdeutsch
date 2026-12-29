import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/pronunciation_button.dart';
import 'package:umdeutsch/preview_app.dart';

/// Vocabulary term and definition in a white row.
class VocabularyRow extends StatelessWidget {
  const VocabularyRow({
    super.key,
    this.onStop,
    required this.word,
    required this.meaning,
    this.onAudio,
    this.audioLabel = 'Play pronunciation',
  });

  final String word;
  final String meaning;
  final Future<void> Function()? onAudio;
  final String audioLabel;

  final Future<void> Function()? onStop;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 64),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(word, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                meaning,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PronunciationButton(label: audioLabel, onStop: onStop, onPlay: onAudio),
      ],
    ),
  );
}

@Preview(name: 'Vocabulary row', group: 'Lesson', size: Size(360, 100))
Widget vocabularyRowPreview() => wrapAppPreview(
  Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: VocabularyRow(
        word: 'der Morgen',
        meaning: 'morning',
        onAudio: _previewVocabularyAudio,
      ),
    ),
  ),
  locale: const Locale('en'),
);

Future<void> _previewVocabularyAudio() async {
  await Future<void>.delayed(const Duration(milliseconds: 800));
}
