import 'dart:ui' as ui;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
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
    final radius = BorderRadius.circular(32);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const [BoxShadow(color: Color(0x59000000), offset: Offset(0, 10), blurRadius: 12)],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: UiKitBlurredSurface(
              blur: blur,
              boundedBlur: selectedIndex == 0,
              tint: WorkoutColors.glass,
              child: CustomPaint(
                isComplex: selectedIndex == 0,
                foregroundPainter: const _TabRim(),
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
                                selected: i == selectedIndex,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(27),
                                    boxShadow: i == selectedIndex
                                        ? const [
                                            BoxShadow(color: Color(0x40000000), offset: Offset(0, 4), blurRadius: 12),
                                          ]
                                        : null,
                                  ),
                                  child: Material(
                                    clipBehavior: Clip.antiAlias,
                                    borderRadius: BorderRadius.circular(27),
                                    color: i == selectedIndex ? const Color(0x1AFFFFFF) : Colors.transparent,
                                    child: Ink(
                                      decoration: i == selectedIndex
                                          ? BoxDecoration(
                                              borderRadius: BorderRadius.circular(27),
                                              gradient: const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [Color(0x2EFFFFFF), Color(0x08FFFFFF)],
                                              ),
                                            )
                                          : null,
                                      child: CustomPaint(
                                        foregroundPainter: i == selectedIndex ? const _TabRim(selected: true) : null,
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
                                                style: i == selectedIndex ? WorkoutText.tabSelected : WorkoutText.tab,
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

class _TabRim extends CustomPainter {
  const _TabRim({this.selected = false});
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final outline = RRect.fromRectAndRadius(bounds, Radius.circular(size.height / 2));
    final normal = Offset(.7 / size.width, .7 / size.height);
    final end = normal / normal.distanceSquared;
    final stroke = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        end,
        selected
            ? const [Color(0x73FFFFFF), Color(0x14FFFFFF), Color(0x40FFFFFF)]
            : const [Color(0xB3FFFFFF), Color(0x24FFFFFF), Color(0x0FFFFFFF), Color(0x73FFFFFF)],
        selected ? const [0, .5, 1] : const [0, .3, .7, 1],
      );
    canvas.save();
    canvas.clipRRect(outline);
    for (final (dy, opacity, sigma) in [(1.0, selected ? .30 : .35, .25), if (!selected) (-1.0, .12, .5)]) {
      final inset = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(bounds.inflate(3))
        ..addRRect(outline.shift(Offset(0, dy)));
      canvas.drawPath(
        inset,
        Paint()
          ..color = Colors.white.withValues(alpha: opacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
      );
    }
    canvas.drawDRRect(RRect.fromRectAndRadius(bounds, Radius.zero), outline.deflate(1), stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TabRim oldDelegate) => selected != oldDelegate.selected;
}

class _NavigationIcon extends StatelessWidget {
  const _NavigationIcon({required this.icon, required this.selected});
  final UiKitNavigationIcon icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ColorFilter? tint;
    if (selected) {
      tint = const ColorFilter.mode(WorkoutColors.accent, BlendMode.srcIn);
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
