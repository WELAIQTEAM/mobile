import 'dart:ui';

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
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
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
                _NavigationIcon(icon: destination.icon),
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
  const _NavigationIcon({required this.icon});
  final UiKitNavigationIcon icon;

  @override
  Widget build(BuildContext context) {
    if (icon == UiKitNavigationIcon.workouts) {
      return Image.asset(
        'assets/uikit/navigation/workouts.png',
        width: 24,
        height: 24,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    final (width, height, left, top) = switch (icon) {
      UiKitNavigationIcon.journal => (3.969, 2.6667, -2.2868, -0.2474),
      UiKitNavigationIcon.progress => (3.8496, 2.5664, -0.6692, -1.4035),
      UiKitNavigationIcon.profile => (3.9385, 2.6256, -2.2333, -1.4205),
      UiKitNavigationIcon.workouts => (1.0, 1.0, 0.0, 0.0),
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
              child: Image.asset(
                'assets/uikit/navigation/fitness_icons.png',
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
Widget uiKitBottomNavigationPreview() => ColoredBox(
  color: UiKitColors.charcoal900,
  child: UiKitBottomNavigation(
    selectedIndex: 0,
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
