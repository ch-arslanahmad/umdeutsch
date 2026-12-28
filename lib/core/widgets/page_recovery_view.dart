import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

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
                      ?.copyWith(color: const Color(0xFF35544D)),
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
  name: 'Recovery · no internet',
  group: 'Components',
  size: Size(390, 844),
)
Widget pageRecoveryNoInternetPreview() {
  return wrapAppPreview(
    PageRecoveryView(
      title: 'You’re offline',
      description: 'Connect to the internet and try again.',
      icon: Icons.cloud_off_outlined,
      retryLabel: 'Retry',
      onRetry: _previewRetry,
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Recovery · local data',
  group: 'Components',
  size: Size(390, 844),
)
Widget pageRecoveryLocalDataPreview() {
  return wrapAppPreview(
    PageRecoveryView(
      title: 'Couldn’t load your progress',
      description: 'Your saved course data is unavailable right now.',
      icon: Icons.error_outline,
      retryLabel: 'Try again',
      onRetry: _previewRetry,
    ),
    locale: const Locale('en'),
  );
}

void _previewRetry() {}
