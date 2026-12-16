import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

enum UiKitNavigationIcon { workouts, progress, aiAgents, profile }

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
    this.blur = true,
    required this.selectedIndex,
    required this.onSelected,
  });

  final bool blur;
  final List<UiKitNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final radius = BorderRadius.circular(32);
    final boundedBlur = selectedIndex == 0 || selectedIndex == 1;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: radius, boxShadow: [theme.navigationShadow]),
          child: ClipRRect(
            borderRadius: radius,
            child: UiKitBlurredSurface(
              blur: blur,
              boundedBlur: boundedBlur,
              tint: theme.transparent,
              child: CustomPaint(
                isComplex: boundedBlur,
                foregroundPainter: UiKitSurfaceRimPainter(
                  corners: radius,
                  gradient: theme.glassRim,
                  innerShadow: theme.glassHighlight,
                ),
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.all(5),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final count = destinations.length;
                      final selectedExtra = selectedIndex >= 0 && selectedIndex < count ? 2.0 : 0.0;
                      final width = count == 0
                          ? 0.0
                          : (constraints.maxWidth - selectedExtra).clamp(0.0, double.infinity) / count;
                      return Row(
                        children: [
                          for (var i = 0; i < destinations.length; i++)
                            SizedBox(
                              width: width + (i == selectedIndex ? selectedExtra : 0),
                              child: Semantics(
                                button: true,
                                enabled: destinations[i].enabled,
                                selected: i == selectedIndex,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(27),
                                    boxShadow: i == selectedIndex ? [theme.selectedTabShadow] : null,
                                  ),
                                  child: Material(
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(27),
                                      side: i == selectedIndex
                                          ? BorderSide(color: theme.colors.borderStrong)
                                          : BorderSide.none,
                                    ),
                                    color: i == selectedIndex ? theme.colors.bgControlStrong : theme.transparent,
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
                                            style: i == selectedIndex
                                                ? theme.type.caption.accent
                                                : theme.type.caption.secondary,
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
                        ],
                      );
                    },
                  ),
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
    final theme = UiKitTheme.of(context);
    final color = switch ((icon, selected)) {
      (_, true) => theme.colors.textAccent,
      (UiKitNavigationIcon.aiAgents, false) => theme.colors.textSecondary.withValues(alpha: .9),
      _ => theme.colors.textSecondary,
    };
    final asset = switch (icon) {
      UiKitNavigationIcon.workouts => Assets.uikit.navigation.workout,
      UiKitNavigationIcon.aiAgents => Assets.uikit.navigation.aiAgentsSelected,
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

@Preview(name: 'Bottom navigation - progress')
Widget uiKitBottomNavigationProgressPreview() => _navigationPreview(1);

@Preview(name: 'Bottom navigation - profile')
Widget uiKitBottomNavigationProfilePreview() => _navigationPreview(3);

Widget _navigationPreview(int selectedIndex) => UiKitPreviewBackground(
  child: UiKitBottomNavigation(
    selectedIndex: selectedIndex,
    onSelected: (_) {},
    destinations: const [
      UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
      UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
      UiKitNavigationDestination(label: 'AI agents', icon: UiKitNavigationIcon.aiAgents),
      UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
    ],
  ),
);
