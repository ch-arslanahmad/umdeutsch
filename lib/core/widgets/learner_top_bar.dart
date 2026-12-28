import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

/// Course identity and learner progress shown above primary screens.
class LearnerTopBar extends StatelessWidget implements PreferredSizeWidget {
  const LearnerTopBar({
    required this.displayName,
    required this.streakCount,
    required this.experiencePoints,
    this.onStreakPressed,
    super.key,
  });

  final String displayName;
  final int streakCount;
  final int experiencePoints;
  final VoidCallback? onStreakPressed;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final name = displayName.trim().isEmpty
        ? strings.genericLearner
        : displayName.trim();

    return Material(
      color: Colors.white,
      child: SizedBox(
        height: preferredSize.height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(
            spacing: 12,
            children: [
              SvgPicture.asset(
                'assets/illustrations/flags/de.svg',
                width: 32,
                height: 24,
                semanticsLabel: strings.germanCourse,
              ),
              Expanded(
                child: Semantics(
                  label: name,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 16,
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: strings.streakLabel(streakCount),
                child: Semantics(
                  button: onStreakPressed != null,
                  label: strings.streakLabel(streakCount),
                  child: InkWell(
                    onTap: onStreakPressed,
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/illustrations/navigation/streak-fill.svg',
                            width: 26,
                            height: 26,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$streakCount',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 22 / 16,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: strings.experiencePoints(experiencePoints),
                child: Semantics(
                  label: strings.experiencePoints(experiencePoints),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/illustrations/navigation/xp-fill.svg',
                        width: 26,
                        height: 26,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        strings.experiencePoints(experiencePoints),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 22 / 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Learner top bar · English',
  group: 'Components',
  size: Size(390, 60),
)
Widget learnerTopBarEnglishPreview() {
  return wrapAppPreview(
    const Scaffold(
      appBar: LearnerTopBar(
        displayName: 'Arslan',
        streakCount: 2,
        experiencePoints: 40,
      ),
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Learner top bar · German',
  group: 'Components',
  size: Size(320, 60),
)
Widget learnerTopBarGermanPreview() {
  return wrapAppPreview(
    const Scaffold(
      appBar: LearnerTopBar(
        displayName: 'Alexander von Deutschland',
        streakCount: 2,
        experiencePoints: 40,
      ),
    ),
    locale: const Locale('de'),
  );
}
