import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';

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
    final radius = BorderRadius.circular(32);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const [BoxShadow(color: Color(0x59000000), offset: Offset(0, 10), blurRadius: 18)],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: UiKitBlurredSurface(
              child: Container(
                height: 64,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: const Color(0x82FFFFFF)),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == selectedIndex,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(27),
                              boxShadow: i == selectedIndex
                                  ? const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 4), blurRadius: 10)]
                                  : null,
                            ),
                            child: Material(
                              clipBehavior: Clip.antiAlias,
                              borderRadius: BorderRadius.circular(27),
                              color: Colors.transparent,
                              child: Ink(
                                decoration: i == selectedIndex
                                    ? BoxDecoration(
                                        borderRadius: BorderRadius.circular(27),
                                        border: Border.all(color: const Color(0x65FFFFFF)),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [Color(0x43FFFFFF), Color(0x1FFFFFFF)],
                                        ),
                                      )
                                    : null,
                                child: InkWell(
                                  onTap: destinations[i].enabled ? () => onSelected(i) : null,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox.square(
                                        dimension: 26,
                                        child: _NavigationIcon(
                                          icon: destinations[i].icon,
                                          selected: i == selectedIndex,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        destinations[i].label,
                                        style: text.navigationTab(i == selectedIndex),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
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
    final ColorFilter? tint;
    if (selected) {
      tint = ColorFilter.mode(UiKitTheme.of(context).accent, BlendMode.srcIn);
    } else if (icon == UiKitNavigationIcon.workouts) {
      tint = const ColorFilter.mode(Color(0xC3FFFFFF), BlendMode.srcIn);
    } else {
      tint = null;
    }
    final asset = switch (icon) {
      UiKitNavigationIcon.workouts => Assets.uikit.navigation.workout,
      UiKitNavigationIcon.journal => Assets.uikit.navigation.journal,
      UiKitNavigationIcon.progress => Assets.uikit.navigation.progress,
      UiKitNavigationIcon.profile => Assets.uikit.navigation.profile,
    };
    return asset.svg(
      colorFilter: tint,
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
