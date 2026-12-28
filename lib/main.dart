import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/data/learner_preferences.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/screens/home_screen.dart';
import 'package:umdeutsch/screens/launch_splash_screen.dart';
import 'package:umdeutsch/screens/welcome_screen.dart';

// runApp runs MyApp which creates learner preferences (localStorage-like storage called SharedPreferences)
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // _lo
  runApp(MyApp(preferences: LearnerPreferences()));
}

class MyApp extends StatefulWidget {
  const MyApp({required this.preferences, super.key});

  final LearnerPreferences preferences;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<_LaunchDestination> _launchDestination = _resolveInitialScreen();

  Future<_LaunchDestination> _resolveInitialScreen() async {
    final hasCompletedWelcome = await widget.preferences.hasCompletedWelcome();
    if (!hasCompletedWelcome) return const _LaunchDestination.welcome();

    final displayName = await widget.preferences.getDisplayName();
    return _LaunchDestination.home(displayName ?? '');
  }

  void _retryLaunch() {
    setState(() {
      _launchDestination = _resolveInitialScreen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'umDeutsch',
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: FutureBuilder<_LaunchDestination>(
        // rebuilds the UI when its Future changes state
        future: _launchDestination,
        builder: (context, snapshot) {
          // function on how to build the UI based on the snapshot of the Future
          // snapshot gives the current state of the Future, which can be loading, done, or error
          if (snapshot.connectionState != ConnectionState.done) {
            return const LaunchSplashScreen();
          }

          // also handles the case where the Future completes with an error
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Something went wrong',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 160,
                      child: AppButton(
                        buttonText: 'Retry',
                        onPressed: _retryLaunch,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final destination = snapshot.data!; // throw an error if null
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
