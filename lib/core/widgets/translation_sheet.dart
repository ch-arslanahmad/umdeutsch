import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/pronunciation_button.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class TranslationSheet extends StatelessWidget {
  const TranslationSheet({
    super.key,
    this.onStop,
    required this.word,
    required this.meaning,
    required this.onPlay,
  });

  final String word;
  final String meaning;
  final Future<void> Function() onPlay;

  final Future<void> Function()? onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l10n.lessonWordMeaning, style: text.labelLarge),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    IconData(
                      0xe4f6,
                      fontFamily: 'PhosphorRegular',
                      fontPackage: 'umdeutsch',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(word, style: text.headlineSmall)),
                PronunciationButton(
                  label: l10n.lessonReplayAudio,
                  onStop: onStop,
                  onPlay: onPlay,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.lessonEnglish.toUpperCase(), style: text.labelSmall),
            const SizedBox(height: 4),
            Text(meaning, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Word meaning · English', group: 'Lesson', size: Size(390, 242))
Widget translationSheetEnglishPreview() => wrapAppPreview(
  Scaffold(
    body: TranslationSheet(
      word: 'der Kaffee',
      meaning: 'coffee',
      onPlay: () async {},
    ),
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Word meaning · Deutsch', group: 'Lesson', size: Size(320, 242))
Widget translationSheetGermanPreview() => wrapAppPreview(
  Scaffold(
    body: TranslationSheet(
      word: 'die Apotheke',
      meaning: 'pharmacy',
      onPlay: () async {},
    ),
  ),
  locale: const Locale('de'),
);
