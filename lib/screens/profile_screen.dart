import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/compact_learning_metric.dart';
import 'package:umdeutsch/core/widgets/course_progress_card.dart';
import 'package:umdeutsch/core/widgets/learner_top_bar.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
import 'package:umdeutsch/core/widgets/settings_app_bar.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

/// The shared learner snapshot supplies every visible metric. Profile neither
/// reads preferences nor owns a separate course or streak model.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.displayName,
    required this.streakCount,
    required this.experiencePoints,
    required this.learnedWordCount,
    required this.completedLessonCount,
    required this.totalLessonCount,
    required this.onDestinationSelected,
    required this.onStreakPressed,
    required this.onSettings,
  });

  final String displayName;
  final int streakCount;
  final int experiencePoints;
  final int learnedWordCount;
  final int completedLessonCount;
  final int totalLessonCount;
  final ValueChanged<MainDestination> onDestinationSelected;
  final VoidCallback onStreakPressed;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: LearnerTopBar(
        displayName: displayName,
        streakCount: streakCount,
        experiencePoints: experiencePoints,
        onStreakPressed: onStreakPressed,
      ),
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.profile,
        onDestinationSelected: onDestinationSelected,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: const PageStorageKey('profile-scroll'),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.navigationProfile,
                          style: theme.textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          strings.profileCourseLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SvgPicture.asset(
                    'assets/branding/mascot-full-body-happy.svg',
                    width: 80,
                    height: 93.714,
                    excludeFromSemantics: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CourseProgressCard(
                completed: completedLessonCount,
                total: totalLessonCount,
                label: strings.homeCourseProgress,
                detail: strings.profileLessonsCompleted(
                  completedLessonCount,
                  totalLessonCount,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: CompactLearningMetric(
                      icon: Icons.local_fire_department,
                      iconAsset:
                          'assets/illustrations/navigation/streak-fill.svg',
                      label: strings.profileStreak,
                      value: strings.streakDuration(streakCount),
                    ),
                  ),
                  Expanded(
                    child: CompactLearningMetric(
                      icon: Icons.edit,
                      iconAsset: 'assets/illustrations/openmoji/pen-1f58a.svg',
                      label: strings.navigationWords,
                      value: '$learnedWordCount',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SettingsLabelHelp(
                translation: strings.settingsTitleTooltip,
                focusable: false,
                child: AppButton(
                  buttonText: strings.settingsTitle,
                  variant: AppButtonVariant.secondary,
                  onPressed: onSettings,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Profile · EN · 390dp', group: 'Pages', size: Size(390, 844))
Widget profileEnglishPreview() => _profilePreview(const Locale('en'));

@Preview(name: 'Profile · EN · 320dp', group: 'Pages', size: Size(320, 844))
Widget profileEnglishNarrowPreview() => _profilePreview(const Locale('en'));

@Preview(name: 'Profile · DE · 390dp', group: 'Pages', size: Size(390, 844))
Widget profileGermanPreview() => _profilePreview(const Locale('de'));

@Preview(name: 'Profile · DE · 320dp', group: 'Pages', size: Size(320, 844))
Widget profileGermanNarrowPreview() => _profilePreview(const Locale('de'));

@Preview(name: 'Profile · First use', group: 'Pages', size: Size(390, 844))
Widget profileFirstUsePreview() =>
    _profilePreview(const Locale('en'), isFirstUse: true);

Widget _profilePreview(Locale locale, {bool isFirstUse = false}) =>
    wrapAppPreview(
      ProfileScreen(
        displayName: 'Arslan',
        streakCount: isFirstUse ? 0 : 3,
        experiencePoints: isFirstUse ? 0 : 60,
        learnedWordCount: isFirstUse ? 0 : 24,
        completedLessonCount: isFirstUse ? 0 : 3,
        totalLessonCount: 5,
        onDestinationSelected: (_) {},
        onStreakPressed: () {},
        onSettings: () {},
      ),
      locale: locale,
    );
