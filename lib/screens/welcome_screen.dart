import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/name_form.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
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
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_displayName.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);
    await widget.onComplete(_displayName);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(displayName: _displayName),
      ),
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
                      SizedBox(
                        width: 180,
                        height: 211,
                        child: FittedBox(
                          child: SvgPicture.asset(
                            'assets/branding/mascot-full-body.svg',
                          ),
                        ),
                      ),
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
                                ?.copyWith(color: const Color(0xFF35544D)),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NameForm(
                            controller: _nameController,
                            labelText: strings.welcomeNameLabel,
                            hintText: strings.welcomeNameHint,
                            helperText: strings.welcomeNameHelper,
                            onNameChanged: (name) {
                              setState(() => _displayName = name);
                            },
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _displayName.isEmpty || _isSaving
                                ? null
                                : _continue,
                            child: Text(strings.welcomeGetStarted),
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

@Preview(name: 'Welcome page · English', group: 'Pages')
Widget welcomeEnglishPreview() {
  return wrapAppPreview(
    WelcomeScreen(onComplete: (_) async {}),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Welcome page · German', group: 'Pages')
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
            child: ElevatedButton(
              onPressed: () {},
              child: Text(strings.welcomeGetStarted),
            ),
          ),
        ),
      ),
    );
  }
}
