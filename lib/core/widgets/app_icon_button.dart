import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

enum AppIconButtonVariant { tactile, flat }

// Use the package's speaker glyph directly because its IconData subclass is
// incompatible with Flutter versions where IconData is final.
const _speakerLowIcon = IconData(
  0xe44c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _speakerHighIcon = IconData(
  0xe44a,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _arrowLeftIcon = IconData(
  0xe058,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);
const _dotsThreeIcon = IconData(
  0xe1fe,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'phosphor_flutter',
);

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = AppIconButtonVariant.tactile, // default value
    this.pressedIcon,
    this.iconSize = 24,
    this.isCircular = false,
    this.isLoading = false,
    this.size = 48,
  });

  final IconData icon;
  final IconData? pressedIcon;
  final double iconSize;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;

  /// Draws a circle for controls such as the audio speaker button.
  final bool isCircular;
  final bool isLoading;
  final double size;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTactile = widget.variant == AppIconButtonVariant.tactile;
    final isActive = widget.onPressed != null || widget.isLoading;
    final icon = _isPressed && widget.pressedIcon != null
        ? widget.pressedIcon!
        : widget.icon;
    final radius = widget.isCircular
        ? BorderRadius.circular(widget.size / 2)
        : BorderRadius.circular(12);
    final foregroundColor = isActive
        ? (isTactile ? theme.colorScheme.onPrimary : theme.colorScheme.primary)
        : theme.colorScheme.onSurfaceVariant;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final backgroundColor = isTactile
        ? (isActive
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest)
        : Colors.transparent;

    return Tooltip(
      message: widget.tooltip,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Material(
          color: isTactile && isActive
              ? AppTheme.actionPressed
              : backgroundColor,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          // Keep the lower tactile edge inside the same tappable target.
          child: InkWell(
            onTap: widget.isLoading ? null : widget.onPressed,
            onTapDown: isActive && !widget.isLoading
                ? (_) => setState(() => _isPressed = true)
                : null,
            onTapUp: isActive && !widget.isLoading
                ? (_) => setState(() => _isPressed = false)
                : null,
            onTapCancel: () => setState(() => _isPressed = false),
            borderRadius: radius,
            splashColor: AppTheme.actionOverlay.withValues(alpha: 0.35),
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.hovered)) {
                return AppTheme.actionOverlay.withValues(alpha: 0.2);
              }
              return null;
            }),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isTactile && isActive)
                  Positioned.fill(
                    bottom: _isPressed ? 0 : 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(
                    top: isTactile && isActive && _isPressed ? 4 : 0,
                  ),
                  child: Center(
                    child: widget.isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: foregroundColor,
                            ),
                          )
                        : AnimatedSwitcher(
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 120),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) {
                              return ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.8,
                                  end: 1,
                                ).animate(animation),
                                child: child,
                              );
                            },
                            child: Icon(
                              icon,
                              key: ValueKey(icon.codePoint),
                              size: widget.iconSize,
                              color: foregroundColor,
                            ),
                          ),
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

class AppAudioButton extends StatelessWidget {
  const AppAudioButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.isLoading = false,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: _speakerLowIcon,
      tooltip: tooltip,
      onPressed: onPressed,
      pressedIcon: _speakerHighIcon,
      iconSize: 22,
      isCircular: true,
      isLoading: isLoading,
    );
  }
}

@Preview(
  name: 'Icon buttons · EN · 320dp',
  group: 'Components',
  size: Size(320, 120),
)
Widget appIconButtonsPreview() {
  return wrapAppPreview(
    const Scaffold(
      body: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconButton(
              icon: _arrowLeftIcon,
              tooltip: 'Back',
              onPressed: _previewIconAction,
            ),
            SizedBox(width: 16),
            AppIconButton(
              icon: _dotsThreeIcon,
              tooltip: 'More options',
              onPressed: _previewIconAction,
              variant: AppIconButtonVariant.flat,
            ),
          ],
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Icon buttons · DE · 320dp',
  group: 'Components',
  size: Size(320, 120),
)
Widget appIconButtonsGerman320Preview() =>
    _iconButtonsPreview(locale: const Locale('de'));

@Preview(
  name: 'Icon buttons · EN · 390dp',
  group: 'Components',
  size: Size(390, 120),
)
Widget appIconButtonsEnglish390Preview() =>
    _iconButtonsPreview(locale: const Locale('en'));

@Preview(
  name: 'Icon buttons · DE · 390dp',
  group: 'Components',
  size: Size(390, 120),
)
Widget appIconButtonsGerman390Preview() =>
    _iconButtonsPreview(locale: const Locale('de'));

Widget _iconButtonsPreview({required Locale locale}) => wrapAppPreview(
  const Scaffold(
    body: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: _arrowLeftIcon,
            tooltip: 'Back',
            onPressed: _previewIconAction,
          ),
          SizedBox(width: 16),
          AppIconButton(
            icon: _dotsThreeIcon,
            tooltip: 'More options',
            onPressed: _previewIconAction,
            variant: AppIconButtonVariant.flat,
          ),
        ],
      ),
    ),
  ),
  locale: locale,
);

@Preview(
  name: 'Audio button · Speaker waves on press',
  group: 'Components',
  size: Size(120, 120),
)
Widget appAudioButtonPlayingPreview() {
  return wrapAppPreview(
    const Scaffold(
      body: Center(
        child: AppAudioButton(
          tooltip: 'Play audio',
          onPressed: _previewIconAction,
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}

void _previewIconAction() {}
