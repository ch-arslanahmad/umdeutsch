import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

enum AppIconButtonVariant { tactile, flat }

const _speakerLowIcon = IconData(
  0xe44c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);
const _speakerHighIcon = IconData(
  0xe44a,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);
const _speakerXIcon = IconData(
  0xe45c,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);
const _arrowLeftIcon = IconData(
  0xe058,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);
const _dotsThreeIcon = IconData(
  0xe1fe,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'umdeutsch',
);

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = AppIconButtonVariant.tactile, // default value
    this.pressedIcon,
    this.playingIcon,
    this.isPlaying = false,
    this.iconSize = 24,
    this.isCircular = false,
    this.outlined = false,
    this.isLoading = false,
    this.size = 48,
  });

  final IconData icon;
  final IconData? pressedIcon;
  final IconData? playingIcon;
  final bool isPlaying;
  final double iconSize;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;

  /// Draws a circle for controls such as the audio speaker button.
  final bool isCircular;
  final bool outlined;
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
    final displayedIcon = widget.isPlaying && widget.playingIcon != null
        ? widget.playingIcon!
        : icon;
    final iconChild = Icon(
      displayedIcon,
      size: widget.iconSize,
      color: foregroundColor,
    );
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
          shape: widget.isCircular
              ? CircleBorder(
                  side: widget.outlined
                      ? const BorderSide(color: AppTheme.borderSubtle)
                      : BorderSide.none,
                )
              : RoundedRectangleBorder(
                  borderRadius: radius,
                  side: widget.outlined
                      ? const BorderSide(color: AppTheme.borderSubtle)
                      : BorderSide.none,
                ),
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
                    bottom: 4,
                    child: Ink(
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(
                    top: isTactile && isActive && _isPressed ? 2 : 0,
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
                              return FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.85,
                                    end: 1,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: KeyedSubtree(
                              key: ValueKey(
                                widget.isPlaying ? 'playing' : icon.codePoint,
                              ),
                              child: iconChild,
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
      icon: onPressed == null ? _speakerXIcon : _speakerLowIcon,
      tooltip: tooltip,
      onPressed: onPressed,
      pressedIcon: _speakerHighIcon,
      iconSize: 24,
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
  name: 'Audio control · Figma states',
  group: 'Components',
  size: Size(390, 120),
)
Widget appAudioButtonStatesPreview() {
  return wrapAppPreview(
    const Scaffold(
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _AudioButtonStatePreview(
              label: 'Idle',
              child: AppAudioButton(
                tooltip: 'Play audio',
                onPressed: _previewIconAction,
              ),
            ),
            _AudioButtonStatePreview(
              label: 'Playing',
              child: AppIconButton(
                icon: _speakerHighIcon,
                tooltip: 'Stop audio',
                onPressed: _previewIconAction,
                isCircular: true,
              ),
            ),
            _AudioButtonStatePreview(
              label: 'Loading',
              child: AppAudioButton(
                tooltip: 'Loading audio',
                onPressed: _previewIconAction,
                isLoading: true,
              ),
            ),
            _AudioButtonStatePreview(
              label: 'Unavailable',
              child: AppAudioButton(
                tooltip: 'Audio unavailable',
                onPressed: null,
              ),
            ),
          ],
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}

class _AudioButtonStatePreview extends StatelessWidget {
  const _AudioButtonStatePreview({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

void _previewIconAction() {}
