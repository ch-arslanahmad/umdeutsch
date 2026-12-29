import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/pronunciation_button.dart';
import 'package:umdeutsch/preview_app.dart';

/// Reading passage presented on a white, bordered card.
class LessonPassage extends StatelessWidget {
  const LessonPassage({
    super.key,
    this.onStop,
    required this.child,
    this.title,
    this.onAudio,
    this.audioLabel = 'Play audio',
  });
  final Widget child;
  final String? title;
  final Future<void> Function()? onAudio;
  final String audioLabel;
  final Future<void> Function()? onStop;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.borderSubtle),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  title!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (onAudio != null)
                PronunciationButton(
                  label: audioLabel,
                  onStop: onStop,
                  onPlay: onAudio,
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        child,
      ],
    ),
  );
}

@Preview(name: 'Lesson passage', group: 'Lesson', size: Size(360, 180))
Widget lessonPassagePreview() => wrapAppPreview(
  Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: LessonPassage(
        title: 'A short story',
        onAudio: () => Future<void>.delayed(const Duration(seconds: 2)),
        child: const Text('Heute gehe ich in den Park.'),
      ),
    ),
  ),
  locale: const Locale('en'),
);
