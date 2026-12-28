import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

enum FormInputValidation { neutral, valid, invalid }

class FormInput extends StatelessWidget {
  const FormInput({
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.helperText,
    required this.onNameChanged,
    this.validation = FormInputValidation.neutral,
    super.key,
  });

  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final String helperText;
  final ValueChanged<String> onNameChanged;
  final FormInputValidation validation;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // The parent owns validation; this maps its status to the field's border color.
    final borderColor = switch (validation) {
      FormInputValidation.neutral => colorScheme.outline,
      FormInputValidation.valid => colorScheme.primary,
      FormInputValidation.invalid => colorScheme.error,
    };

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
        Container(
          // Own the border here so the bottom edge can be thicker than the sides.
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3ED),
            borderRadius: BorderRadius.circular(12),
            border: Border(
              top: BorderSide(color: borderColor),
              left: BorderSide(color: borderColor),
              right: BorderSide(color: borderColor),
              bottom: BorderSide(
                color: borderColor,
                width: 3,
              ), // Thicker bottom border for emphasis
            ),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(
              fontFamily: 'Atkinson Hyperlegible Next',
              fontSize: 16,
              height: 24 / 16,
              color: Color(0xFF142D37),
            ),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            // Report the trimmed value to the caller so it can own form state.
            onChanged: (value) => onNameChanged(value.trim()),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(
                fontFamily: 'Atkinson Hyperlegible Next',
                fontSize: 16,
                height: 24 / 16,
                color: Color(0xFF526A62),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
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

@Preview(name: 'Form input', group: 'Components')
Widget formInputEnglishPreview() {
  return wrapAppPreview(const _FormInputPreview(), locale: const Locale('en'));
}

@Preview(name: 'Form input · Valid', group: 'Components')
Widget formInputValidPreview() {
  return wrapAppPreview(
    const _FormInputPreview(
      validation: FormInputValidation.valid,
      initialName: 'Alex',
    ),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Form input · Invalid', group: 'Components')
Widget formInputInvalidPreview() {
  return wrapAppPreview(
    const _FormInputPreview(validation: FormInputValidation.invalid),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Form input · Deutsch', group: 'Components')
Widget formInputGermanPreview() {
  return wrapAppPreview(const _FormInputPreview(), locale: const Locale('de'));
}

class _FormInputPreview extends StatefulWidget {
  const _FormInputPreview({
    this.validation = FormInputValidation.neutral,
    this.initialName = '',
  });

  final FormInputValidation validation;
  final String initialName;

  @override
  State<_FormInputPreview> createState() => _FormInputPreviewState();
}

class _FormInputPreviewState extends State<_FormInputPreview> {
  late final _controller = TextEditingController(text: widget.initialName);

  // Dispose the preview's controller when its widget is removed.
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
              child: FormInput(
                controller: _controller,
                labelText: strings.welcomeNameLabel,
                hintText: strings.welcomeNameHint,
                helperText: strings.welcomeNameHelper,
                validation: widget.validation,
                onNameChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }
}
