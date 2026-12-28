import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/animated_mascot.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/form_input.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/navigation/app_page_route.dart';
import 'package:umdeutsch/preview_app.dart';
import 'package:umdeutsch/screens/home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({required this.onComplete, super.key});

  final Future<void> Function(String displayName) onComplete;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nameController = TextEditingController();
  String _displayName = '';
  // Keep the field neutral until the user edits, then validate the trimmed name.
  bool _hasEditedName = false;
  bool _isSaving = false;

  // a stateful function to handle the disposal of the when the widget is removed from the widget tree.
  //This is important to prevent memory leaks and ensure that resources are properly cleaned up.
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_displayName.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await widget.onComplete(_displayName);

      // mounted means that the widget is currently shown on the screen.
      // for an async task like login, a request to a server, or a database operation,
      //the widget may be removed from the widget tree by going back by the user or other methods before the task is completed.
      // so we need to check if the widget is still mounted before navigating to the next screen.

      if (!mounted) return; // Check if the widget is still mounted before navigating to the next screen.
    } finally {
      // if mounted, set the state to false to indicate that the saving process is complete.
      //     // Resets the loading spinner if an error occurs and the user is still on screen

      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    Navigator.of(context).pushReplacement<void, void>(
      AppPageRoute<void>(builder: (_) => HomeScreen(displayName: _displayName)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AnimatedMascot(),
                      const SizedBox(height: 24),
                      Column(
                        children: [
                          Text(
                            strings.welcomeHeading,
                            style: Theme.of(context).textTheme.headlineLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            strings.welcomeDescription,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontFamily: 'Atkinson Hyperlegible Next',
                                  color: const Color(0xFF35544D),
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FormInput(
                            controller: _nameController,
                            labelText: strings.welcomeNameLabel,
                            hintText: strings.welcomeNameHint,
                            helperText: strings.welcomeNameHelper,
                            validation: !_hasEditedName
                                ? FormInputValidation.neutral
                                : _displayName.isEmpty
                                ? FormInputValidation.invalid
                                : FormInputValidation.valid,
                            // The parent stores each edit and rebuilds with its new status.
                            onNameChanged: (name) {
                              setState(() {
                                _displayName = name;
                                _hasEditedName = true;
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            buttonText: strings.welcomeGetStarted,
                            isLoading: _isSaving,
                            onPressed: _displayName.trim().isEmpty || _isSaving
                                ? null
                                : () async {
                                    await _continue();
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

@Preview(name: 'Welcome page · English', group: 'Pages', size: Size(390, 844))
Widget welcomeEnglishPreview() {
  return wrapAppPreview(
    WelcomeScreen(onComplete: (_) async {}),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Welcome page · German', group: 'Pages', size: Size(390, 844))
Widget welcomeGermanPreview() {
  return wrapAppPreview(
    WelcomeScreen(onComplete: (_) async {}),
    locale: const Locale('de'),
  );
}

@Preview(name: 'Get started button · English', group: 'Components')
Widget getStartedButtonEnglishPreview() {
  return wrapAppPreview(
    const _GetStartedButtonPreview(),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Get started button · German', group: 'Components')
Widget getStartedButtonGermanPreview() {
  return wrapAppPreview(
    const _GetStartedButtonPreview(),
    locale: const Locale('de'),
  );
}

class _GetStartedButtonPreview extends StatelessWidget {
  const _GetStartedButtonPreview();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: AppButton(
              buttonText: strings.welcomeGetStarted,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
  }
}
