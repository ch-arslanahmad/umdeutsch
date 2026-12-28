import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/data/preferences/learner_preferences.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/screens/welcome_screen.dart';

void main() => runApp(MyApp(preferences: LearnerPreferences()));

class MyApp extends StatelessWidget {
  const MyApp({required this.preferences, super.key});

  final LearnerPreferences preferences;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'umDeutsch',
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: WelcomeScreen(onComplete: preferences.completeWelcome),
      debugShowCheckedModeBanner: false,
    );
  }
}
