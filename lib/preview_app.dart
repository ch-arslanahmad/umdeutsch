import 'package:flutter/material.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';

// Gives isolated widget previews the same theme and localization as the app.
Widget wrapAppPreview(Widget child, {required Locale locale}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    home: child,
  );
}
