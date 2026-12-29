import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/pronunciation_button.dart';
import 'package:umdeutsch/core/widgets/tappable_word.dart';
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
    this.gloss,
    this.onLookup,
  });

  final String word;
  final String meaning;
  final Future<void> Function()? onAudio;
  final String audioLabel;
  final Future<void> Function()? onStop;

  /// Optional two-tap lookup for learned words without changing row styling.
  final String? gloss;
  final Future<void> Function()? onLookup;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            height: 28 / 20,
          ),
        ),
        Text(
          meaning,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            height: 20 / 14,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: gloss == null
                ? text
                : WordLookupTarget(
                    label: word,
                    gloss: gloss,
                    onLookup: onLookup,
                    child: text,
                  ),
          ),
          const SizedBox(width: 8),
          PronunciationButton(
            label: audioLabel,
            onStop: onStop,
            onPlay: onAudio,
          ),
        ],
      ),
    );
  }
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

@Preview(
  name: 'Learned word lookup · English',
  group: 'Components',
  size: Size(390, 132),
)
Widget vocabularyRowLookupEnglishPreview() => wrapAppPreview(
  Scaffold(
    body: Padding(
      padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
      child: VocabularyRow(
        word: 'der Kaffee',
        meaning: 'coffee · noun, masculine',
        gloss: 'coffee',
        onLookup: () async {},
        onAudio: _previewVocabularyAudio,
        onStop: () async {},
      ),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Learned compound · German',
  group: 'Components',
  size: Size(320, 160),
)
Widget vocabularyRowLongCompoundGermanPreview() => wrapAppPreview(
  Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: VocabularyRow(
        word: 'die Geschwindig\u00ADkeitsbegrenzung',
        meaning: 'speed limit · Nomen, feminin',
        gloss: 'speed limit',
        onLookup: () async {},
        audioLabel: 'Aussprache abspielen',
        onAudio: _previewVocabularyAudio,
        onStop: () async {},
      ),
    ),
  ),
  locale: const Locale('de'),
);

Future<void> _previewVocabularyAudio() async {
  await Future<void>.delayed(const Duration(milliseconds: 800));
}
