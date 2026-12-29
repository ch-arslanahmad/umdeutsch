import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

enum MainDestination { home, practice, words, profile }

/// Shared four-tab bar; route changes are supplied by the owning screen.
class MainBottomNavigation extends StatefulWidget {
  const MainBottomNavigation({
    required this.selectedDestination,
    this.onDestinationSelected,
    super.key,
  });

  final MainDestination selectedDestination;
  // Taps remain active even when no destination route is wired yet.
  final ValueChanged<MainDestination>? onDestinationSelected;

  @override
  State<MainBottomNavigation> createState() => _MainBottomNavigationState();
}

class _MainBottomNavigationState extends State<MainBottomNavigation> {
  late MainDestination _selectedDestination = widget.selectedDestination;

  @override
  void didUpdateWidget(covariant MainBottomNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDestination != widget.selectedDestination) {
      _selectedDestination = widget.selectedDestination;
    }
  }

  void _select(MainDestination destination) {
    if (widget.onDestinationSelected == null) return;
    setState(() => _selectedDestination = destination);
    widget.onDestinationSelected?.call(destination);
  }

  VoidCallback _onSelect(MainDestination destination) {
    return () => _select(destination);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    const selectedColor = AppTheme.textPrimary;
    const defaultColor = AppTheme.textSecondary;

    return Material(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 80,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  _NavigationItem(
                    label: strings.navigationHome,
                    tooltip: strings.navigationHomeTooltip,
                    isSelected: _selectedDestination == MainDestination.home,
                    onTap: _onSelect(MainDestination.home),
                    iconAsset: 'assets/illustrations/navigation/house-fill.svg',
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                  ),
                  _NavigationItem(
                    label: strings.navigationPractice,
                    tooltip: strings.navigationPracticeTooltip,
                    isSelected:
                        _selectedDestination == MainDestination.practice,
                    onTap: _onSelect(MainDestination.practice),
                    iconAsset: 'assets/illustrations/navigation/repeat.svg',
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                  ),
                  _NavigationItem(
                    label: strings.navigationWords,
                    tooltip: strings.navigationWordsTooltip,
                    isSelected: _selectedDestination == MainDestination.words,
                    onTap: _onSelect(MainDestination.words),
                    iconAsset: 'assets/illustrations/navigation/books.svg',
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                  ),
                  _NavigationItem(
                    label: strings.navigationProfile,
                    tooltip: strings.navigationProfileTooltip,
                    isSelected: _selectedDestination == MainDestination.profile,
                    onTap: _onSelect(MainDestination.profile),
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                    profileArt: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatefulWidget {
  const _NavigationItem({
    required this.label,
    required this.tooltip,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
    required this.defaultColor,
    this.iconAsset,
    this.profileArt = false,
  });

  final String label;
  final String tooltip;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color defaultColor;
  final String? iconAsset;
  final bool profileArt;

  @override
  State<_NavigationItem> createState() => _NavigationItemState();
}

class _NavigationItemState extends State<_NavigationItem> {
  bool _isPressed = false;
  bool _isFocused = false;

  void _setPressed(bool isPressed) {
    if (_isPressed != isPressed) {
      setState(() => _isPressed = isPressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foregroundColor = widget.isSelected
        ? widget.selectedColor
        : widget.defaultColor;
    final iconScale = _isPressed ? 0.94 : 1.0;
    final focusRing = _isFocused
        ? Border.all(color: AppTheme.actionLink, width: 1)
        : null;
    final content = widget.profileArt
        ? SizedBox(
            width: 64,
            height: 64,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.brandSunshine,
                border:
                    focusRing ??
                    (widget.isSelected
                        ? Border.all(color: AppTheme.actionLink, width: 2)
                        : null),
              ),
              child: Center(
                child: AnimatedScale(
                  scale: iconScale,
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeOut,
                  child: SvgPicture.asset(
                    'assets/branding/mascot-front.svg',
                    width: 48,
                    height: 48,
                    semanticsLabel: widget.label,
                  ),
                ),
              ),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                width: 56,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? AppTheme.accentReward
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: focusRing,
                ),
                child: AnimatedScale(
                  scale: iconScale,
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeOut,
                  child: SvgPicture.asset(
                    widget.iconAsset!,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      foregroundColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foregroundColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 20 / 14,
                ),
              ),
            ],
          );

    final item = Semantics(
      selected: widget.isSelected,
      tooltip: widget.tooltip,
      child: InkWell(
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onFocusChange: (isFocused) {
          if (_isFocused != isFocused) {
            setState(() => _isFocused = isFocused);
          }
        },
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        child: SizedBox(height: 64, child: Center(child: content)),
      ),
    );

    return Expanded(
      child: Tooltip(
        message: widget.tooltip,
        excludeFromSemantics: true,
        triggerMode: TooltipTriggerMode.longPress,
        preferBelow: false,
        verticalOffset: 32,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.textPrimary,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontFamily: AppTheme.bodyFont,
          fontSize: 14,
          height: 20 / 14,
          color: Colors.white,
        ),
        child: item,
      ),
    );
  }
}

@Preview(
  name: 'Bottom navigation · English',
  group: 'Components',
  size: Size(390, 80),
)
Widget mainBottomNavigationEnglishPreview() {
  return wrapAppPreview(
    Scaffold(
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.home,
        onDestinationSelected: (_) {},
      ),
    ),
    locale: const Locale('en'),
  );
}

@Preview(
  name: 'Bottom navigation · German',
  group: 'Components',
  size: Size(320, 80),
)
Widget mainBottomNavigationGermanPreview() {
  return wrapAppPreview(
    Scaffold(
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.home,
        onDestinationSelected: (_) {},
      ),
    ),
    locale: const Locale('de'),
  );
}
