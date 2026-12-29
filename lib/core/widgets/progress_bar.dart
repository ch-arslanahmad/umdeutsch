import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({required this.value, this.correction = false, super.key});

  final double value;
  final bool correction;

  @override
  Widget build(BuildContext context) {
    final progress = value.clamp(0.0, 1.0);
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 14,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.progressTrack,
          borderRadius: BorderRadius.circular(7),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: correction
                    ? [AppTheme.feedbackWarning, AppTheme.feedbackWarningEdge]
                    : [AppTheme.progressGradientStart, primary],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Progress bar · zero', group: 'Components', size: Size(320, 80))
Widget progressBarZeroPreview() {
  return wrapAppPreview(
    const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: ProgressBar(value: 0)),
      ),
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Progress bar · current',
  group: 'Components',
  size: Size(320, 80),
)
Widget progressBarCurrentPreview() {
  return wrapAppPreview(
    const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: ProgressBar(value: 0.4)),
      ),
    ),
    locale: const Locale('en'),
  );
}
