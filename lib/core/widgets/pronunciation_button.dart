import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
import 'package:umdeutsch/preview_app.dart';

const _speakerLow = IconData(
  0xe44c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);
const _speakerHigh = IconData(
  0xe44a,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);

class PronunciationButton extends StatefulWidget {
  const PronunciationButton({
    super.key,
    required this.label,
    required this.onPlay,
  });
  final String label;
  final Future<void> Function()? onPlay;

  @override
  State<PronunciationButton> createState() => _PronunciationButtonState();
}

class _PronunciationButtonState extends State<PronunciationButton> {
  bool _playing = false;

  Future<void> _play() async {
    if (_playing || widget.onPlay == null) return;
    setState(() => _playing = true);
    try {
      await widget.onPlay!();
    } finally {
      if (mounted) setState(() => _playing = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppIconButton(
    icon: _speakerLow,
    playingIcon: _speakerHigh,
    isPlaying: _playing,
    tooltip: widget.label,
    onPressed: widget.onPlay == null ? null : _play,
    isCircular: true,
    iconSize: 28,
  );
}

@Preview(
  name: 'Pronunciation button',
  group: 'Learning components',
  size: Size(100, 100),
)
Widget pronunciationButtonPreview() => wrapAppPreview(
  Scaffold(
    body: Center(
      child: PronunciationButton(
        label: 'Play pronunciation',
        onPlay: () => Future<void>.delayed(const Duration(seconds: 2)),
      ),
    ),
  ),
  locale: const Locale('en'),
);
