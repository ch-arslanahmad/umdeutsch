import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

/// Layout-matched placeholder for one VocabularyRow; the viewport owns count.
class VocabularyRowSkeleton extends StatelessWidget {
  const VocabularyRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _placeholder(136, 16, 4),
                const SizedBox(height: 8),
                _placeholder(92, 12, 4),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _placeholder(48, 48, 12),
        ],
      ),
    ),
  );

  Widget _placeholder(double width, double height, double radius) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppTheme.progressTrack,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

@Preview(
  name: 'Vocabulary row skeleton',
  group: 'Components',
  size: Size(320, 104),
)
Widget vocabularyRowSkeletonPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(padding: EdgeInsets.all(20), child: VocabularyRowSkeleton()),
  ),
  locale: const Locale('en'),
);
