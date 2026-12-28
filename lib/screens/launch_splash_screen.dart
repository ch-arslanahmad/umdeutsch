import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class LaunchSplashScreen extends StatelessWidget {
  const LaunchSplashScreen({super.key});

  static const _sunshine = Color(0xFFFFE27B);

  @override
  Widget build(BuildContext context) {
    final tip = AppLocalizations.of(context)!.launchTip;

    return Scaffold(
      backgroundColor: _sunshine,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 260,
              height: 260 * 328 / 280,
              child: SvgPicture.asset(
                'assets/branding/mascot-full-body.svg',
                fit: BoxFit.fill,
              ),
            ),
            const SizedBox(height: 24),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ümDeutsch',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  tip,
                  style: const TextStyle(
                    fontFamily: 'Atkinson Hyperlegible Next',
                    fontSize: 14,
                    height: 20 / 14,
                    color: Color(0xFF124C42),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'App launch · English', group: 'Pages', size: Size(390, 844))
Widget appLaunchEnglishPreview() {
  return wrapAppPreview(const LaunchSplashScreen(), locale: const Locale('en'));
}

@Preview(name: 'App launch · German', group: 'Pages', size: Size(320, 844))
Widget appLaunchGermanPreview() {
  return wrapAppPreview(const LaunchSplashScreen(), locale: const Locale('de'));
}
