import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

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
    final text = theme.text;
    return SafeArea(
      top: false,
      child: GlassTabBar.bottom(
        selectedIndex: selectedIndex,
        onTabSelected: (index) {
          if (destinations[index].enabled) onSelected(index);
        },
        horizontalPadding: 16,
        verticalPadding: 8,
        barHeight: 64,
        barBorderRadius: 32,
        iconLabelSpacing: 2,
        iconSize: 26,
        selectedLabelStyle: text.navigationSelectedLabel.copyWith(color: theme.accent, fontWeight: FontWeight.w600),
        unselectedLabelStyle: text.navigationLabel.copyWith(color: const Color(0xBFFFFFFF), fontWeight: FontWeight.w600),
        tabs: [
          for (final destination in destinations)
            GlassTab(
              label: destination.label,
              icon: _NavigationIcon(icon: destination.icon, selected: false),
              activeIcon: _NavigationIcon(icon: destination.icon, selected: true),
            ),
        ],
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
    final color = selected ? UiKitTheme.of(context).accent : const Color(0xBFFFFFFF);
    final asset = switch (icon) {
      UiKitNavigationIcon.workouts => Assets.uikit.navigation.workout,
      UiKitNavigationIcon.journal => Assets.uikit.navigation.journal,
      UiKitNavigationIcon.progress => Assets.uikit.navigation.progress,
      UiKitNavigationIcon.profile => Assets.uikit.navigation.profile,
    };
    return asset.svg(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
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
