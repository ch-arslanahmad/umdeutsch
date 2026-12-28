import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

const _cloudSlashIcon = IconData(
  0xe1b6,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _databaseIcon = IconData(
  0xe1de,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);

class PageRecoveryView extends StatelessWidget {
  const PageRecoveryView({
    required this.title,
    required this.description,
    required this.icon,
    required this.retryLabel,
    required this.onRetry,
    this.isRetrying = false,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 48),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 160,
                  child: AppButton(
                    buttonText: retryLabel,
                    onPressed: onRetry,
                    isLoading: isRetrying,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Recovery · offline · EN · 320dp',
  group: 'Components',
  size: Size(320, 844),
)
Widget pageRecoveryNoInternetPreview() {
  return wrapAppPreview(
    PageRecoveryView(
      title: 'You’re offline',
      description: 'Connect to the internet and try again.',
      icon: _cloudSlashIcon,
      retryLabel: 'Retry',
      onRetry: _previewRetry,
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Recovery · local data · EN · 390dp',
  group: 'Components',
  size: Size(390, 844),
)
Widget pageRecoveryLocalDataPreview() {
  return wrapAppPreview(
    Builder(
      builder: (context) {
        final strings = AppLocalizations.of(context)!;
        return PageRecoveryView(
          title: strings.homeLocalDataTitle,
          description: strings.homeLocalDataDescription,
          icon: _databaseIcon,
          retryLabel: strings.homeRetry,
          onRetry: _previewRetry,
        );
      },
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Recovery · local data · DE · 320dp',
  group: 'Components',
  size: Size(320, 844),
)
Widget pageRecoveryLocalDataGermanPreview() => wrapAppPreview(
  Builder(
    builder: (context) {
      final strings = AppLocalizations.of(context)!;
      return PageRecoveryView(
        title: strings.homeLocalDataTitle,
        description: strings.homeLocalDataDescription,
        icon: _databaseIcon,
        retryLabel: strings.homeRetry,
        onRetry: _previewRetry,
      );
    },
  ),
  locale: const Locale('de'),
);

@Preview(
  name: 'Recovery · local data · EN · 320dp',
  group: 'Components',
  size: Size(320, 844),
)
Widget pageRecoveryLocalDataEnglish320Preview() => wrapAppPreview(
  Builder(
    builder: (context) {
      final strings = AppLocalizations.of(context)!;
      return PageRecoveryView(
        title: strings.homeLocalDataTitle,
        description: strings.homeLocalDataDescription,
        icon: _databaseIcon,
        retryLabel: strings.homeRetry,
        onRetry: _previewRetry,
      );
    },
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Recovery · local data · DE · 390dp',
  group: 'Components',
  size: Size(390, 844),
)
Widget pageRecoveryLocalDataGerman390Preview() => wrapAppPreview(
  Builder(
    builder: (context) {
      final strings = AppLocalizations.of(context)!;
      return PageRecoveryView(
        title: strings.homeLocalDataTitle,
        description: strings.homeLocalDataDescription,
        icon: _databaseIcon,
        retryLabel: strings.homeRetry,
        onRetry: _previewRetry,
      );
    },
  ),
  locale: const Locale('de'),
);

void _previewRetry() {}
