import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/learner_top_bar.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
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
      appBar: LearnerTopBar(
        displayName: name,
        streakCount: 0,
        experiencePoints: 0,
      ),
      bottomNavigationBar: const MainBottomNavigation(
        selectedDestination: MainDestination.home,
        onDestinationSelected: _ignoreDestination,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              strings.homePageTitle,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

void _ignoreDestination(MainDestination destination) {}

@Preview(name: 'Home page · English', group: 'Pages', size: Size(390, 844))
Widget homeEnglishPreview() {
  return wrapAppPreview(
    const HomeScreen(displayName: 'Alex'),
    locale: const Locale('en'),
  );
}

@Preview(name: 'Home page · German', group: 'Pages', size: Size(390, 844))
Widget homeGermanPreview() {
  return wrapAppPreview(
    const HomeScreen(displayName: 'Alex'),
    locale: const Locale('de'),
  );
}
