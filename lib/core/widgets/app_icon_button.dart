import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/preview_app.dart';

enum AppIconButtonVariant { tactile, flat }

// Use the package's speaker glyph directly because its IconData subclass is
// incompatible with Flutter versions where IconData is final.
const _speakerHighIcon = IconData(
  0xe44a,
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
    this.isCircular = false,
    this.isLoading = false,
    this.iconScale = 1,
    this.size = 48,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;

  /// Draws a circle for controls such as the audio speaker button.
  final bool isCircular;
  final bool isLoading;
  final double iconScale;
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
    final radius = widget.isCircular
        ? BorderRadius.circular(widget.size / 2)
        : BorderRadius.circular(12);
    final foregroundColor = isActive
        ? (isTactile ? theme.colorScheme.onPrimary : theme.colorScheme.primary)
        : theme.colorScheme.onSurfaceVariant;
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
                        : AnimatedScale(
                            scale: widget.iconScale,
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            child: Icon(
                              widget.icon,
                              size: 24,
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
    this.isPlaying = false,
    this.isLoading = false,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final bool isPlaying;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: _speakerHighIcon,
      tooltip: tooltip,
      onPressed: onPressed,
      isCircular: true,
      isLoading: isLoading,
      iconScale: isPlaying ? 1.15 : 1,
    );
  }
}

@Preview(
  name: 'Icon buttons · Tactile and flat',
  group: 'Components',
  size: Size(220, 120),
)
Widget appIconButtonsPreview() {
  return wrapAppPreview(
    const Scaffold(
      body: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Back',
              onPressed: _previewIconAction,
            ),
            SizedBox(width: 16),
            AppIconButton(
              icon: Icons.more_horiz,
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
  name: 'Audio button · Playing',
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
          isPlaying: true,
        ),
      ),
    ),
    locale: const Locale('en'),
  );
}

void _previewIconAction() {}
