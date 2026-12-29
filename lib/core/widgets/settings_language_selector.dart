import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

const _check = IconData(0xe182, fontFamily: 'PhosphorRegular');

/// The two supported interface locales. Selecting is a request to the owner;
/// the highlighted option only changes after an accepted, persisted choice.
class SettingsLanguageSelector extends StatelessWidget {
  const SettingsLanguageSelector({
    super.key,
    required this.localeCode,
    required this.englishLabel,
    required this.germanLabel,
    required this.onSelected,
  });

  final String localeCode;
  final String englishLabel;
  final String germanLabel;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      // Same sunken surface used by FormInput.
      color: AppTheme.surfaceSunken,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            label: englishLabel,
            flag: 'assets/illustrations/flags/gb.svg',
            selected: localeCode == 'en',
            onTap: onSelected == null || localeCode == 'en'
                ? null
                : () => onSelected!('en'),
          ),
          const SizedBox(height: 4),
          _LanguageOption(
            label: germanLabel,
            flag: 'assets/illustrations/flags/de.svg',
            selected: localeCode == 'de',
            onTap: onSelected == null || localeCode == 'de'
                ? null
                : () => onSelected!('de'),
          ),
        ],
      ),
    ),
  );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.flag,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String flag;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: selected
          ? const BorderSide(color: AppTheme.actionLink, width: 2)
          : BorderSide.none,
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppTheme.accentReward : Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 14 : 12,
                vertical: 10,
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    flag,
                    width: 32,
                    height: 24,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 22 / 16,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    const Icon(_check, size: 24, color: AppTheme.textPrimary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Language selector · EN · 390dp',
  group: 'Controls',
  size: Size(390, 148),
)
Widget settingsLanguageSelectorEnglishPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: _LanguageSelectorPreview(),
    ),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Language selector · DE · 320dp',
  group: 'Controls',
  size: Size(320, 148),
)
Widget settingsLanguageSelectorGermanPreview() => wrapAppPreview(
  const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(20),
      child: _LanguageSelectorPreview(german: true),
    ),
  ),
  locale: const Locale('de'),
);

class _LanguageSelectorPreview extends StatefulWidget {
  const _LanguageSelectorPreview({this.german = false});
  final bool german;
  @override
  State<_LanguageSelectorPreview> createState() =>
      _LanguageSelectorPreviewState();
}

class _LanguageSelectorPreviewState extends State<_LanguageSelectorPreview> {
  late String _locale = widget.german ? 'de' : 'en';
  @override
  Widget build(BuildContext context) => SettingsLanguageSelector(
    localeCode: _locale,
    englishLabel: 'English',
    germanLabel: widget.german ? 'Deutsch' : 'German (Deutsch)',
    onSelected: (code) => setState(() => _locale = code),
  );
}
