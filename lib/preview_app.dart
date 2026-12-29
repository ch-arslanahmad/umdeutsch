import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';

// Widget Previewer runs the app as a dependency. Load the bundled font under
// its standalone family name only in that preview environment. Production
// IconData uses the root app FontManifest's unprefixed PhosphorRegular family.
final Future<void> _previewIconFont = _loadPreviewIconFont();
Future<void> _loadPreviewIconFont() async {
  final ByteData data;
  try {
    data = await rootBundle.load(
      'packages/umdeutsch/assets/fonts/phosphor/Phosphor-Regular.ttf',
    );
  } catch (_) {
    return; // Standalone app / native widget capture already loads this font.
  }
  final loader = FontLoader('PhosphorRegular')..addFont(Future.value(data));
  await loader.load();
}

// Gives isolated widget previews the same theme and localization as the app.
Widget wrapAppPreview(Widget child, {required Locale locale}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => FutureBuilder<void>(
      future: _previewIconFont,
      builder: (context, snapshot) => DefaultAssetBundle(
        bundle: _PreviewAssetBundle(rootBundle),
        child: child!,
      ),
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
