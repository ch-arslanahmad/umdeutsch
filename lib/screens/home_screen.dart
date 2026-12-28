import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.displayName, super.key});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final name = displayName.trim().isEmpty
        ? strings.genericLearner
        : displayName;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              strings.homeWelcome(name),
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Home page · English', group: 'Pages')
Widget homeEnglishPreview() {
  return wrapAppPreview(
    const HomeScreen(displayName: 'Alex'),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Home page · German', group: 'Pages')
Widget homeGermanPreview() {
  return wrapAppPreview(
    const HomeScreen(displayName: 'Alex'),
    locale: const Locale('de'),
  );
}
