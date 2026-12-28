import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

enum MainDestination { home, practice, words, profile }

/// Shared four-tab bar; route changes are supplied by the owning screen.
class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({
    required this.selectedDestination,
    this.onDestinationSelected,
    super.key,
  });

  final MainDestination selectedDestination;
  // Leave unset until the owning screen connects destination routes.
  final ValueChanged<MainDestination>? onDestinationSelected;

  VoidCallback? _onSelect(MainDestination destination) {
    final onSelect = onDestinationSelected;
    return onSelect == null ? null : () => onSelect(destination);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    const selectedColor = Color(0xFF142D37);
    const defaultColor = Color(0xFF35544D);

    return Material(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFD2DDD5))),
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
                    isSelected: selectedDestination == MainDestination.home,
                    onTap: _onSelect(MainDestination.home),
                    iconAsset: 'assets/illustrations/navigation/house-fill.svg',
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                  ),
                  _NavigationItem(
                    label: strings.navigationPractice,
                    isSelected: selectedDestination == MainDestination.practice,
                    onTap: _onSelect(MainDestination.practice),
                    iconAsset: 'assets/illustrations/navigation/repeat.svg',
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                  ),
                  _NavigationItem(
                    label: strings.navigationWords,
                    isSelected: selectedDestination == MainDestination.words,
                    onTap: _onSelect(MainDestination.words),
                    iconAsset: 'assets/illustrations/navigation/books.svg',
                    selectedColor: selectedColor,
                    defaultColor: defaultColor,
                  ),
                  _NavigationItem(
                    label: strings.navigationProfile,
                    isSelected: selectedDestination == MainDestination.profile,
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

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
    required this.defaultColor,
    this.iconAsset,
    this.profileArt = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color selectedColor;
  final Color defaultColor;
  final String? iconAsset;
  final bool profileArt;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = isSelected ? selectedColor : defaultColor;
    final content = profileArt
        ? SizedBox(
            width: 52,
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: const Color(0xFF124C42), width: 2)
                    : null,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/branding/mascot-front.svg',
                  width: 44,
                  height: 44,
                  semanticsLabel: label,
                ),
              ),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFFFD45A)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SvgPicture.asset(
                  iconAsset!,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    foregroundColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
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
      button: onTap != null,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(height: 64, child: Center(child: content)),
      ),
    );

    return Expanded(
      child: profileArt ? Tooltip(message: label, child: item) : item,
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
