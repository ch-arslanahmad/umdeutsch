import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/data/learner_preferences.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/screens/home_screen.dart';
import 'package:umdeutsch/screens/launch_splash_screen.dart';
import 'package:umdeutsch/screens/welcome_screen.dart';

void main() => runApp(MyApp(preferences: LearnerPreferences()));

class MyApp extends StatefulWidget {
  const MyApp({required this.preferences, super.key});

  final LearnerPreferences preferences;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Future<_LaunchDestination> _launchDestination =
      _restoreLaunchDestination();

  Future<_LaunchDestination> _restoreLaunchDestination() async {
    final hasCompletedWelcome = await widget.preferences.hasCompletedWelcome();
    if (!hasCompletedWelcome) return const _LaunchDestination.welcome();

    final displayName = await widget.preferences.getDisplayName();
    return _LaunchDestination.home(displayName ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'umDeutsch',
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: FutureBuilder<_LaunchDestination>(
        future: _launchDestination,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LaunchSplashScreen();
          }

          final destination = snapshot.data!;
          if (destination.displayName case final displayName?) {
            return HomeScreen(displayName: displayName);
          }

          return WelcomeScreen(onComplete: widget.preferences.completeWelcome);
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _LaunchDestination {
  const _LaunchDestination.welcome() : displayName = null;
  const _LaunchDestination.home(this.displayName);

  final String? displayName;
}
