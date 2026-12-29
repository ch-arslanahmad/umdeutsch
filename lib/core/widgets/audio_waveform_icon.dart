import 'package:flutter/material.dart';

/// Small waveform mark used while a voice sample is playing.
class AudioWaveformIcon extends StatelessWidget {
  const AudioWaveformIcon({
    super.key,
    required this.color,
    this.isPlaying = true,
    this.compact = false,
  });

  final Color color;
  final bool isPlaying;
  final bool compact;

  static const _playingHeights = <double>[6, 12, 18, 10, 22, 14, 8, 16, 5];
  static const _idleHeights = <double>[6, 9, 12, 8, 11, 7, 5, 9, 5];

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      for (
        var index = compact ? 2 : 0;
        index < (compact ? 7 : _playingHeights.length);
        index++
      )
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 0.5 : 1.5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            width: 3,
            height: isPlaying ? _playingHeights[index] : _idleHeights[index],
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
    ],
  );
}
