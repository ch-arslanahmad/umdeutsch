import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/core/widgets/pronunciation_button.dart';
import 'package:umdeutsch/core/widgets/app_icon_button.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

/// One modal surface and dismiss treatment for all vocabulary lookups.
Future<void> showWordTranslationSheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  showDragHandle: false,
  isScrollControlled: true,
  barrierColor: AppTheme.textPrimary.withValues(alpha: 0.32),
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    side: BorderSide(color: AppTheme.borderSubtle),
  ),
  clipBehavior: Clip.antiAlias,
  builder: builder,
);

class TranslationSheet extends StatelessWidget {
  const TranslationSheet({
    super.key,
    this.onStop,
    this.illustrationAsset,
    required this.word,
    required this.meaning,
    required this.onPlay,
  });

  final String word;
  final String meaning;
  final String? illustrationAsset;
  final Future<void> Function() onPlay;

  final Future<void> Function()? onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.lessonWordMeaning,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 20 / 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AppIconButton(
                  variant: AppIconButtonVariant.flat,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const IconData(0xe4f6, fontFamily: 'PhosphorRegular'),
                  iconSize: 22,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            word,
                            style: text.bodyMedium?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              height: 32 / 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        PronunciationButton(
                          label: l10n.lessonReplayAudio,
                          onStop: onStop,
                          onPlay: onPlay,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.lessonEnglish.toUpperCase(),
                                style: text.bodyMedium?.copyWith(
                                  fontSize: 12,
                                  height: 18 / 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(meaning, style: text.bodyMedium),
                            ],
                          ),
                        ),
                        if (illustrationAsset != null) ...[
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: SvgPicture.asset(
                              illustrationAsset!,
                              width: 57.6,
                              height: 57.6,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Word meaning · English', group: 'Lesson', size: Size(390, 242))
Widget translationSheetEnglishPreview() => wrapAppPreview(
  Scaffold(
    body: TranslationSheet(
      word: 'der Kaffee',
      meaning: 'coffee',
      onPlay: () async {},
    ),
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Word meaning · Deutsch', group: 'Lesson', size: Size(320, 242))
Widget translationSheetGermanPreview() => wrapAppPreview(
  Scaffold(
    body: TranslationSheet(
      word: 'die Apotheke',
      meaning: 'pharmacy',
      onPlay: () async {},
    ),
  ),
  locale: const Locale('de'),
);

@Preview(
  name: 'Learned word meaning · illustrated',
  group: 'Components',
  size: Size(320, 220),
)
Widget translationSheetIllustratedPreview() => wrapAppPreview(
  Scaffold(
    body: TranslationSheet(
      word: 'der Kaffee',
      meaning: 'coffee · masculine noun',
      illustrationAsset: 'assets/illustrations/openmoji/hot-beverage-2615.svg',
      onPlay: () async {},
      onStop: () async {},
    ),
  ),
  locale: const Locale('en'),
);
