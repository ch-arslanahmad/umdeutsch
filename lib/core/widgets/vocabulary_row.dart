import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
import 'package:umdeutsch/core/widgets/audio_waveform_icon.dart';
import 'package:umdeutsch/preview_app.dart';

const _speakerLow = IconData(
  0xe44c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);

/// Vocabulary term and definition in a white row.
class VocabularyRow extends StatefulWidget {
  const VocabularyRow({
    super.key,
    required this.word,
    required this.meaning,
    this.onAudio,
    this.audioLabel = 'Play pronunciation',
  });

  final String word;
  final String meaning;
  final Future<void> Function()? onAudio;
  final String audioLabel;

  @override
  State<VocabularyRow> createState() => _VocabularyRowState();
}

class _VocabularyRowState extends State<VocabularyRow> {
  bool _isPlaying = false;

  Future<void> _playAudio() async {
    final play = widget.onAudio;
    if (play == null || _isPlaying) return;

    setState(() => _isPlaying = true);
    try {
      await play();
    } finally {
      if (mounted) setState(() => _isPlaying = false);
    }
  }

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
              Text(widget.word, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                widget.meaning,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        AppIconButton(
          icon: _speakerLow,
          tooltip: widget.audioLabel,
          onPressed: widget.onAudio == null ? null : _playAudio,
          isCircular: true,
          iconSize: 28,
          isPlaying: _isPlaying,
          playingChild: const AudioWaveformIcon(
            color: Colors.white,
            compact: true,
          ),
        ),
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
