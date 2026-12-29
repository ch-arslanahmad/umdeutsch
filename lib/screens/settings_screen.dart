import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/form_input.dart';
import 'package:umdeutsch/core/widgets/profile_immersion_dialog.dart';
import 'package:umdeutsch/core/widgets/settings_app_bar.dart';
import 'package:umdeutsch/core/widgets/settings_language_selector.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

/// Settings is an inner route. The owner persists the name and language, and
/// refreshes the app's MaterialApp locale while leaving this route mounted.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.displayName,
    required this.localeCode,
    required this.confirmationVariant,
    required this.onSaveName,
    required this.onLocaleChanged,
    required this.onConfirmShown,
    required this.onBack,
  });

  final String displayName;
  final String localeCode;

  /// 0 and 1 identify the next switch-back confirmation variant.
  final int confirmationVariant;
  final Future<void> Function(String name) onSaveName;
  final Future<void> Function(String localeCode) onLocaleChanged;
  final Future<void> Function(int nextVariant) onConfirmShown;
  final VoidCallback onBack;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

enum _PendingSetting { name, language }

class _SettingsScreenState extends State<SettingsScreen> {
  late String _savedName = widget.displayName.trim();
  late final _controller = TextEditingController(text: _savedName);
  late String _localeCode = widget.localeCode;
  late int _nextVariant = widget.confirmationVariant;
  bool _edited = false;
  _PendingSetting? _pending;
  _PendingSetting? _error;

  bool get _busy => _pending != null;
  String get _nameDraft => _controller.text.trim();
  bool get _canSave =>
      !_busy && _nameDraft.isNotEmpty && _nameDraft != _savedName;

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.displayName != oldWidget.displayName) {
      final unchanged = _nameDraft == _savedName;
      _savedName = widget.displayName.trim();
      if (unchanged) {
        _controller.text = _savedName;
      }
    }
    if (widget.localeCode != oldWidget.localeCode) {
      _localeCode = widget.localeCode;
    }
    if (widget.confirmationVariant != oldWidget.confirmationVariant) {
      _nextVariant = widget.confirmationVariant;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!_canSave) return;
    final name = _nameDraft;
    FocusScope.of(context).unfocus();
    setState(() {
      _pending = _PendingSetting.name;
      _error = null;
    });
    try {
      await widget.onSaveName(name);
      if (!mounted) return;
      setState(() {
        _savedName = name;
        _controller.text = name;
        _edited = false;
      });
    } catch (_) {
      if (mounted) setState(() => _error = _PendingSetting.name);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _selectLanguage(String code) async {
    if (_busy || code == _localeCode) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _pending = _PendingSetting.language;
      _error = null;
    });
    try {
      if (_localeCode == 'de' && code == 'en') {
        final second = _nextVariant == 1;
        final next = second ? 0 : 1;
        // An opening consumes the current variant even when German is kept.
        await widget.onConfirmShown(next);
        if (!mounted) return;
        _nextVariant = next;
        if (await _showSwitchBack(second) != true) return;
        if (!mounted) return;
      }
      await widget.onLocaleChanged(code);
      if (!mounted) return;
      setState(() => _localeCode = code);
    } catch (_) {
      if (mounted) setState(() => _error = _PendingSetting.language);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<bool?> _showSwitchBack(bool second) {
    final strings = AppLocalizations.of(context)!;
    return showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      backgroundColor: AppTheme.surfaceBase,
      barrierColor: AppTheme.surfaceBase,
      shape: const RoundedRectangleBorder(),
      sheetAnimationStyle: MediaQuery.of(context).disableAnimations
          ? AnimationStyle.noAnimation
          : null,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height,
        child: ProfileImmersionDialog(
          eyebrow: strings.settingsImmersionEyebrow,
          title: second
              ? strings.settingsImmersionTitleB
              : strings.settingsImmersionTitleA,
          description: second
              ? strings.settingsImmersionBodyB
              : strings.settingsImmersionBodyA,
          recommendation: strings.settingsRecommended,
          reassurance: strings.settingsReassurance,
          primaryLabel: strings.settingsKeepGerman,
          onPrimary: () => Navigator.of(sheetContext).pop(false),
          secondaryLabel: strings.settingsSwitchEnglish,
          onSecondary: () => Navigator.of(sheetContext).pop(true),
        ),
      ),
    );
  }

  Widget _errorMessage(BuildContext context, String message) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.error,
        fontSize: 14,
        height: 20 / 14,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final validation = !_edited || _nameDraft == _savedName
        ? FormInputValidation.neutral
        : _nameDraft.isEmpty
        ? FormInputValidation.invalid
        : FormInputValidation.valid;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: SettingsAppBar(
          title: strings.settingsTitle,
          backLabel: MaterialLocalizations.of(context).backButtonTooltip,
          onBack: _busy ? null : widget.onBack,
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AbsorbPointer(
                  absorbing: _busy,
                  child: FormInput(
                    controller: _controller,
                    labelText: strings.settingsDisplayName,
                    hintText: strings.welcomeNameHint,
                    helperText: strings.settingsNameHelp,
                    validation: validation,
                    onNameChanged: (_) => setState(() {
                      _edited = true;
                      if (_error == _PendingSetting.name) _error = null;
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  buttonText: strings.settingsSaveName,
                  isLoading: _pending == _PendingSetting.name,
                  onPressed: _canSave ? _saveName : null,
                ),
                if (_error == _PendingSetting.name) ...[
                  const SizedBox(height: 8),
                  _errorMessage(context, strings.settingsSaveError),
                ],
                const SizedBox(height: 12),
                SettingsLabelHelp(
                  translation: strings.settingsLanguageTooltip,
                  child: Text(
                    strings.settingsLanguage,
                    style: AppTheme.cardHeadingStyle.copyWith(
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SettingsLanguageSelector(
                  localeCode: _localeCode,
                  // Language names are identifiable by their own language,
                  // including while the interface is German.
                  englishLabel: 'English',
                  germanLabel: strings.settingsGerman,
                  onSelected: _busy ? null : _selectLanguage,
                ),
                if (_pending == _PendingSetting.language) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 4),
                  Text(
                    strings.loadingPleaseWait,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (_error == _PendingSetting.language) ...[
                  const SizedBox(height: 8),
                  _errorMessage(context, strings.settingsSaveError),
                ],
                const SizedBox(height: 12),
                Text(
                  strings.settingsLanguageHelp,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Settings · EN · 390dp', group: 'Pages', size: Size(390, 844))
Widget settingsEnglishPreview() => const _SettingsPreview();

@Preview(name: 'Settings · EN · 320dp', group: 'Pages', size: Size(320, 844))
Widget settingsEnglishNarrowPreview() => const _SettingsPreview();

@Preview(name: 'Settings · DE · 390dp', group: 'Pages', size: Size(390, 844))
Widget settingsGermanPreview() => const _SettingsPreview(localeCode: 'de');

@Preview(name: 'Settings · DE · 320dp', group: 'Pages', size: Size(320, 844))
Widget settingsGermanNarrowPreview() =>
    const _SettingsPreview(localeCode: 'de');

/// Interactive fixture: name edits, language changes and both confirmations
/// work in the preview without touching real learner preferences.
class _SettingsPreview extends StatefulWidget {
  const _SettingsPreview({this.localeCode = 'en'});
  final String localeCode;

  @override
  State<_SettingsPreview> createState() => _SettingsPreviewState();
}

class _SettingsPreviewState extends State<_SettingsPreview> {
  late String _localeCode = widget.localeCode;
  String _name = 'Arslan';
  int _nextVariant = 0;

  @override
  Widget build(BuildContext context) => wrapAppPreview(
    SettingsScreen(
      displayName: _name,
      localeCode: _localeCode,
      confirmationVariant: _nextVariant,
      onSaveName: (name) async => setState(() => _name = name),
      onLocaleChanged: (code) async => setState(() => _localeCode = code),
      onConfirmShown: (next) async => setState(() => _nextVariant = next),
      onBack: () {},
    ),
    locale: Locale(_localeCode),
  );
}
