import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.isLoading = false,
  });

  final String buttonText;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loadingText = AppLocalizations.of(context)!.loadingPleaseWait;
    final isActive = widget.onPressed != null || widget.isLoading;
    final disabledStates = {WidgetState.disabled};
    final disabledBackground =
        theme.elevatedButtonTheme.style?.backgroundColor?.resolve(
          disabledStates,
        ) ??
        theme.colorScheme.surfaceContainerHighest;
    final disabledForeground =
        theme.elevatedButtonTheme.style?.foregroundColor?.resolve(
          disabledStates,
        ) ??
        theme.colorScheme.onSurfaceVariant;
    final backgroundColor = isActive
        ? theme.colorScheme.primary
        : disabledBackground;
    final foregroundColor = isActive
        ? theme.colorScheme.onPrimary
        : disabledForeground;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isActive ? AppTheme.actionPressed : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: isActive && !_isPressed ? 4 : 0),
          child: Material(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: isActive
                    ? Border(
                        top: BorderSide(color: AppTheme.actionPressed),
                        left: BorderSide(color: AppTheme.actionPressed),
                        right: BorderSide(color: AppTheme.actionPressed),
                        bottom: _isPressed
                            ? BorderSide(color: AppTheme.actionPressed)
                            : BorderSide.none,
                      )
                    : null,
              ),
              child: InkWell(
                onTap: widget.isLoading ? null : widget.onPressed,
                onTapDown: isActive && !widget.isLoading
                    ? (_) => setState(() => _isPressed = true)
                    : null,
                onTapUp: isActive && !widget.isLoading
                    ? (_) => setState(() => _isPressed = false)
                    : null,
                onTapCancel: () => setState(() => _isPressed = false),
                borderRadius: BorderRadius.circular(12),
                splashColor: AppTheme.actionOverlay.withValues(alpha: 0.35),
                overlayColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.pressed) ||
                      states.contains(WidgetState.hovered)) {
                    return AppTheme.actionOverlay.withValues(alpha: 0.2);
                  }
                  return null;
                }),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: isActive && _isPressed ? 4 : 0,
                    left: 12,
                    right: 12,
                  ),
                  child: Center(
                    child: widget.isLoading
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: foregroundColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                loadingText,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontFamily: 'Atkinson Hyperlegible Next',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  height: 22 / 16,
                                  color: foregroundColor,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            widget.buttonText,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontFamily: 'Atkinson Hyperlegible Next',
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 22 / 16,
                              color: foregroundColor,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'App button · Loading',
  group: 'Components',
  size: Size(360, 120),
)
Widget appButtonLoadingPreview() {
  return wrapAppPreview(
    Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: AppButton(
            buttonText: 'Get started',
            onPressed: () {},
            isLoading: true,
          ),
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}
