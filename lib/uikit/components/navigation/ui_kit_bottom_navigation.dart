import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

enum UiKitNavigationIcon { workouts, journal, progress, profile }

class UiKitNavigationDestination {
  const UiKitNavigationDestination({required this.label, required this.icon, this.enabled = true});

  final String label;
  final UiKitNavigationIcon icon;
  final bool enabled;
}

class UiKitBottomNavigation extends StatelessWidget {
  const UiKitBottomNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<UiKitNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitBlurredSurface(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.navigationSurface,
          border: Border(top: BorderSide(color: theme.navigationSeparator, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < destinations.length; index++)
                Expanded(
                  child: _NavigationItem(
                    destination: destinations[index],
                    selected: index == selectedIndex,
                    onTap: destinations[index].enabled ? () => onSelected(index) : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({required this.destination, required this.selected, required this.onTap});

  final UiKitNavigationDestination destination;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).text;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: destination.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: 8, top: 5, right: 8, bottom: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _NavigationIcon(icon: destination.icon, selected: selected),
                const SizedBox(height: 2),
                ExcludeSemantics(
                  child: Text(
                    destination.label,
                    style: selected ? text.navigationSelectedLabel : text.navigationLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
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

class _NavigationIcon extends StatelessWidget {
  const _NavigationIcon({required this.icon, required this.selected});
  final UiKitNavigationIcon icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (icon == UiKitNavigationIcon.workouts && selected) {
      return Assets.uikit.navigation.workouts.image(
        width: 24,
        height: 24,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    final image = switch ((icon, selected)) {
      (UiKitNavigationIcon.journal, true) => Assets.uikit.navigation.journalSelected,
      (UiKitNavigationIcon.profile, true) => Assets.uikit.navigation.profileSelected,
      _ => Assets.uikit.navigation.fitnessIcons,
    };
    final (width, height, left, top) = switch ((icon, selected)) {
      (UiKitNavigationIcon.journal, true) => (1.5238, 1.3926, -0.2578, -0.1951),
      (UiKitNavigationIcon.profile, true) => (2.2069, 1.4713, -0.5934, -0.1652),
      (UiKitNavigationIcon.journal, _) => (3.969, 2.6667, -2.2868, -0.2474),
      (UiKitNavigationIcon.progress, _) => (3.8496, 2.5664, -0.6692, -1.4035),
      (UiKitNavigationIcon.profile, _) => (3.9385, 2.6256, -2.2333, -1.4205),
      (UiKitNavigationIcon.workouts, _) => (3.0236, 2.0157, -0.4429, -0.1063),
    };
    return ClipRect(
      child: SizedBox.square(
        dimension: 24,
        child: Stack(
          children: [
            Positioned(
              left: left * 24,
              top: top * 24,
              width: width * 24,
              height: height * 24,
              child: image.image(
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Bottom navigation')
Widget uiKitBottomNavigationPreview() => _navigationPreview(0);

@Preview(name: 'Bottom navigation - journal')
Widget uiKitBottomNavigationJournalPreview() => _navigationPreview(1);

@Preview(name: 'Bottom navigation - profile')
Widget uiKitBottomNavigationProfilePreview() => _navigationPreview(3);

Widget _navigationPreview(int selectedIndex) => ColoredBox(
  color: UiKitColors.charcoal900,
  child: UiKitBottomNavigation(
    selectedIndex: selectedIndex,
    onSelected: (_) {},
    destinations: const [
      UiKitNavigationDestination(
        label: 'Тренировки',
        icon: UiKitNavigationIcon.workouts,
      ),
      UiKitNavigationDestination(
        label: 'Журнал',
        icon: UiKitNavigationIcon.journal,
      ),
      UiKitNavigationDestination(
        label: 'Прогресс',
        icon: UiKitNavigationIcon.progress,
        enabled: false,
      ),
      UiKitNavigationDestination(
        label: 'Профиль',
        icon: UiKitNavigationIcon.profile,
      ),
    ],
  ),
);
