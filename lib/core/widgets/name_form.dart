import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class NameForm extends StatelessWidget {
  const NameForm({
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.helperText,
    required this.onNameChanged,
    super.key,
  });

  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final String helperText;
  final ValueChanged<String> onNameChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontFamily: 'Atkinson Hyperlegible Next',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 20 / 14,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: 'Atkinson Hyperlegible Next',
            fontSize: 16,
            height: 24 / 16,
            color: Color(0xFF142D37),
          ),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onChanged: (value) => onNameChanged(value.trim()),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontFamily: 'Atkinson Hyperlegible Next',
              fontSize: 16,
              height: 24 / 16,
              color: Color(0xFF526A62),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F3ED),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colorScheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colorScheme.primary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          helperText,
          style: const TextStyle(
            fontFamily: 'Atkinson Hyperlegible Next',
            fontSize: 14,
            height: 20 / 14,
            color: Color(0xFF526A62),
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Name form · English', group: 'Components')
Widget nameFormEnglishPreview() {
  return wrapAppPreview(const _NameFormPreview(), locale: const Locale('en'));
}

@Preview(name: 'Name form · German', group: 'Components')
Widget nameFormGermanPreview() {
  return wrapAppPreview(const _NameFormPreview(), locale: const Locale('de'));
}

class _NameFormPreview extends StatefulWidget {
  const _NameFormPreview();

  @override
  State<_NameFormPreview> createState() => _NameFormPreviewState();
}

class _NameFormPreviewState extends State<_NameFormPreview> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: NameForm(
                controller: _controller,
                labelText: strings.welcomeNameLabel,
                hintText: strings.welcomeNameHint,
                helperText: strings.welcomeNameHelper,
                onNameChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }
}
