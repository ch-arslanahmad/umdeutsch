import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

enum AppButtonVariant { primary, secondary, ghost, critical, warning }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.leadingIcon,
    this.edgeDepth = 4,
  });

  final String buttonText;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? leadingIcon;
  final double edgeDepth;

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
    const disabledStates = {WidgetState.disabled};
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
    final palette = _paletteFor(widget.variant);
    final backgroundColor = isActive
        ? (_isPressed ? palette.pressedBackground : palette.background)
        : widget.variant == AppButtonVariant.ghost
        ? Colors.transparent
        : disabledBackground;
    final foregroundColor = isActive ? palette.foreground : disabledForeground;
    final hasTactileEdge = isActive && widget.variant != AppButtonVariant.ghost;
    final edgeColor = hasTactileEdge ? palette.edge : Colors.transparent;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Material(
        color: edgeColor,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        // The InkWell covers the exposed 4 dp edge as part of the 48 dp target.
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
          splashColor: palette.splash,
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)) {
              return palette.overlay.withValues(alpha: 0.2);
            }
            return null;
          }),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasTactileEdge)
                Positioned.fill(
                  bottom: widget.edgeDepth,
                  child: Ink(
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border(
                        top: BorderSide(color: edgeColor),
                        left: BorderSide(color: edgeColor),
                        right: BorderSide(color: edgeColor),
                        bottom: BorderSide(color: edgeColor),
                      ),
                    ),
                  ),
                )
              else
                Positioned.fill(
                  child: Ink(
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(
                  top: hasTactileEdge && _isPressed ? widget.edgeDepth / 2 : 0,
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
                              style: _labelStyle(theme, foregroundColor),
                            ),
                          ],
                        )
                      : widget.leadingIcon == null
                      ? Text(
                          widget.buttonText,
                          style: _labelStyle(theme, foregroundColor),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.leadingIcon,
                              size: 24,
                              color: foregroundColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.buttonText,
                              style: _labelStyle(theme, foregroundColor),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _AppButtonPalette _paletteFor(AppButtonVariant variant) {
    return switch (variant) {
      AppButtonVariant.primary => _AppButtonPalette(
        background: Theme.of(context).colorScheme.primary,
        foreground: Theme.of(context).colorScheme.onPrimary,
        pressedBackground: Theme.of(context).colorScheme.primary,
        edge: AppTheme.actionPressed,
        splash: AppTheme.actionOverlay.withValues(alpha: 0.35),
        overlay: AppTheme.actionOverlay,
      ),
      AppButtonVariant.secondary => _AppButtonPalette(
        background: Colors.white,
        foreground: const Color(0xFF124C42),
        pressedBackground: AppTheme.actionSecondaryPressed,
        edge: Theme.of(context).colorScheme.outline,
        splash: const Color(0xFF124C42).withValues(alpha: 0.12),
        overlay: AppTheme.actionSecondaryHover,
      ),
      AppButtonVariant.ghost => _AppButtonPalette(
        background: Colors.transparent,
        foreground: const Color(0xFF124C42),
        pressedBackground: AppTheme.actionSecondaryPressed,
        edge: Colors.transparent,
        splash: const Color(0xFF124C42).withValues(alpha: 0.12),
        overlay: AppTheme.actionSecondaryHover,
      ),
      AppButtonVariant.critical => _AppButtonPalette(
        background: Theme.of(context).colorScheme.error,
        foreground: Colors.white,
        pressedBackground: Theme.of(context).colorScheme.error,
        edge: AppTheme.feedbackErrorEdge,
        splash: Colors.white.withValues(alpha: 0.28),
        overlay: Colors.white.withValues(alpha: 0.14),
      ),
      AppButtonVariant.warning => _AppButtonPalette(
        background: AppTheme.feedbackWarning,
        foreground: const Color(0xFF142D37),
        pressedBackground: AppTheme.feedbackWarning,
        edge: AppTheme.feedbackWarningEdge,
        splash: const Color(0xFF142D37).withValues(alpha: 0.16),
        overlay: const Color(0xFF142D37).withValues(alpha: 0.08),
      ),
    };
  }

  TextStyle _labelStyle(ThemeData theme, Color foregroundColor) {
    return theme.textTheme.labelLarge!.copyWith(
      fontFamily: 'Atkinson Hyperlegible Next',
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 22 / 16,
      color: foregroundColor,
    );
  }
}

class _AppButtonPalette {
  const _AppButtonPalette({
    required this.background,
    required this.foreground,
    required this.pressedBackground,
    required this.edge,
    required this.splash,
    required this.overlay,
  });

  final Color background;
  final Color foreground;
  final Color pressedBackground;
  final Color edge;
  final Color splash;
  final Color overlay;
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

@Preview(
  name: 'App button · Variants',
  group: 'Components',
  size: Size(360, 360),
)
Widget appButtonVariantsPreview() {
  return wrapAppPreview(
    Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final variant in AppButtonVariant.values) ...[
              AppButton(
                buttonText: switch (variant) {
                  AppButtonVariant.primary => 'Primary',
                  AppButtonVariant.secondary => 'Secondary',
                  AppButtonVariant.ghost => 'Ghost',
                  AppButtonVariant.critical => 'Critical',
                  AppButtonVariant.warning => 'Warning',
                },
                onPressed: () {},
                variant: variant,
              ),
              if (variant != AppButtonVariant.warning)
                const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}
