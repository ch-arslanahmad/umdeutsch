import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class LaunchSplashScreen extends StatelessWidget {
  const LaunchSplashScreen({super.key});

  static const _sunshine = AppTheme.brandSunshine;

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
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppTheme.actionLink,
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
