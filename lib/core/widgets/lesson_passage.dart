import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
import 'package:umdeutsch/preview_app.dart';

const _speakerLow = IconData(
  0xe44c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);

/// Reading passage presented on a white, bordered card.
class LessonPassage extends StatelessWidget {
  const LessonPassage({
    super.key,
    required this.child,
    this.title,
    this.onAudio,
    this.audioLabel = 'Play audio',
  });
  final Widget child;
  final String? title;
  final VoidCallback? onAudio;
  final String audioLabel;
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
                AppIconButton(
                  icon: _speakerLow,
                  tooltip: audioLabel,
                  onPressed: onAudio,
                  isCircular: true,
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
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: LessonPassage(
        title: 'A short story',
        child: Text('Heute gehe ich in den Park.'),
      ),
    ),
  ),
  locale: const Locale('en'),
);
