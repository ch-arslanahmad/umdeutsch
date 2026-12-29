import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    builder: (context, child) => DefaultAssetBundle(
      bundle: _PreviewAssetBundle(rootBundle),
      child: child!,
    ),
    home: child,
  );
}

/// The preview scaffold consumes this app as a package, so app assets live
/// under its package prefix in the scaffold's asset manifest.
class _PreviewAssetBundle extends CachingAssetBundle {
  _PreviewAssetBundle(this.delegate);
  final AssetBundle delegate;

  @override
  Future<ByteData> load(String key) async {
    if (key.startsWith('assets/')) {
      try {
        return await delegate.load('packages/umdeutsch/$key');
      } catch (_) {
        // The standalone app keeps its assets at the original path.
      }
    }
    return delegate.load(key);
  }
}
