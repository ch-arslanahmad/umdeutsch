import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/preview_app.dart';

const _wifiSlashIcon = IconData(
  0xe4f2,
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
    this.isCritical = false,
    this.iconColor,
    this.showScaffold = true,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool isRetrying;
  final bool isCritical;
  final Color? iconColor;
  final bool showScaffold;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 48,
                color:
                    iconColor ??
                    (isCritical ? Theme.of(context).colorScheme.error : null),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 24 / 20,
                  color: isCritical
                      ? Theme.of(context).colorScheme.error
                      : AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 20 / 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  buttonText: retryLabel,
                  onPressed: onRetry,
                  isLoading: isRetrying,
                  variant: isCritical
                      ? AppButtonVariant.critical
                      : AppButtonVariant.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return showScaffold ? Scaffold(body: content) : content;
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
      title: 'No internet connection',
      description: 'Reconnect and try again.',
      icon: _wifiSlashIcon,
      iconColor: AppTheme.feedbackWarningEdge,
      retryLabel: 'Retry',
      onRetry: _previewRetry,
    ),
    locale: const Locale('en'),
  );
}

void _previewRetry() {}
