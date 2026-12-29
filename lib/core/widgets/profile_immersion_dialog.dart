import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

const _caretRight = IconData(0xe13a, fontFamily: 'PhosphorRegular');

/// The automatic introduction and both switch-back confirmations share the
/// same full-height composition. State and persistence remain with the caller.
/// Supply actual localized copy, including the approved bilingual strings.
class ProfileImmersionDialog extends StatelessWidget {
  const ProfileImmersionDialog({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.recommendation,
    this.reassurance,
    this.guideDescription,
    this.guideSteps = const [],
    this.isSaving = false,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String? recommendation;
  final String? reassurance;
  final String? guideDescription;
  final List<({String label, String translation})> guideSteps;
  final bool isSaving;

  bool get _automatic => secondaryLabel == null;

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.surfaceBase,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        reverse: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const SizedBox(height: 16),
              SvgPicture.asset(
                _automatic
                    ? 'assets/branding/mascot-full-body-happy.svg'
                    : 'assets/branding/mascot-full-body-worried.svg',
                width: 112,
                height: 131.2,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 16),
              _buildSheet(context),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildSheet(BuildContext context) {
    final theme = Theme.of(context);
    final metadata = theme.textTheme.bodySmall?.copyWith(
      fontSize: 12,
      height: 18 / 12,
      color: AppTheme.textSecondary,
    );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.fromBorderSide(BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                eyebrow,
                style: metadata?.copyWith(color: AppTheme.actionLink),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppTheme.sectionHeadingStyle.copyWith(
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(description, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              if (guideDescription != null) ...[
                _LanguageGuide(
                  description: guideDescription!,
                  steps: guideSteps,
                ),
                const SizedBox(height: 12),
              ],
              if (recommendation != null) ...[
                Text(recommendation!, style: metadata),
                const SizedBox(height: 4),
              ],
              AppButton(
                buttonText: primaryLabel,
                onPressed: isSaving ? null : onPrimary,
                isLoading: isSaving && _automatic,
              ),
              if (secondaryLabel != null) ...[
                const SizedBox(height: 8),
                AppButton(
                  buttonText: secondaryLabel!,
                  onPressed: isSaving ? null : onSecondary,
                  variant: AppButtonVariant.secondary,
                  isLoading: isSaving,
                ),
              ],
              if (reassurance != null) ...[
                const SizedBox(height: 12),
                Text(reassurance!, style: metadata),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageGuide extends StatelessWidget {
  const _LanguageGuide({required this.description, required this.steps});
  final String description;
  final List<({String label, String translation})> steps;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppTheme.surfaceSunken,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 20 / 14,
            ),
          ),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var index = 0; index < steps.length; index++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (index > 0) ...[
                        const Icon(
                          _caretRight,
                          size: 12,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Tooltip(
                        message: steps[index].translation,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              steps[index].label,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    fontSize: 14,
                                    height: 20 / 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}

@Preview(
  name: 'Immersion · Automatic · 390dp',
  group: 'Overlays',
  size: Size(390, 844),
)
Widget profileImmersionAutomaticPreview() => wrapAppPreview(
  Scaffold(
    body: ProfileImmersionDialog(
      eyebrow: '3 LEKTIONEN ABGESCHLOSSEN',
      title: 'Jetzt auf Deutsch!',
      description: 'Your app is now in German so you can practise as you go.',
      guideDescription:
          'Change back anytime: tap the mascot, then follow the language path.',
      guideSteps: const [
        (label: 'Profil', translation: 'Profile'),
        (label: 'Einstellungen', translation: 'Settings'),
        (label: 'Sprache', translation: 'Language'),
      ],
      primaryLabel: 'Weiter auf Deutsch',
      onPrimary: () {},
    ),
  ),
  locale: const Locale('de'),
);

@Preview(
  name: 'Immersion · Switch back A · 390dp',
  group: 'Overlays',
  size: Size(390, 844),
)
Widget profileImmersionConfirmationAPreview() => _switchPreview(false);

@Preview(
  name: 'Immersion · Switch back B · 320dp',
  group: 'Overlays',
  size: Size(320, 844),
)
Widget profileImmersionConfirmationBPreview() => _switchPreview(true);

Widget _switchPreview(bool second) => wrapAppPreview(
  Scaffold(
    body: ProfileImmersionDialog(
      eyebrow: 'SPRACHE',
      title: second
          ? 'Bitte, bitte! Bleib noch ein bisschen bei Deutsch.'
          : 'Noch ein bisschen Deutsch?',
      description: second
          ? 'Pretty please? A little more German! Think German, speak German, be a little German.'
          : 'German helps you practise every day. Choose what works for you.',
      primaryLabel: 'Deutsch behalten',
      onPrimary: () {},
      secondaryLabel: 'Zu Englisch wechseln',
      onSecondary: () {},
      recommendation: 'Empfohlen für die Immersion',
      reassurance: 'Du kannst die Sprache jederzeit wieder ändern.',
    ),
  ),
  locale: const Locale('de'),
);
