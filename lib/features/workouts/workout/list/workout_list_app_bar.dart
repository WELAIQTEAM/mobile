import 'dart:ui' show lerpDouble;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WorkoutListAppBar extends SliverPersistentHeaderDelegate {
  const WorkoutListAppBar({
    required this.insets,
    required this.textScale,
    required this.title,
    required this.elapsed,
    required this.completedSets,
    required this.totalSets,
    required this.segments,
    required this.currentIndex,
    required this.onBack,
    required this.onFinish,
  });

  final EdgeInsets insets;
  final TextScaler textScale;
  final String title;
  final Widget elapsed;
  final int completedSets, totalSets, currentIndex;
  final List<WorkoutSegmentState> segments;
  final VoidCallback onBack;
  final VoidCallback? onFinish;

  double get _expandedProgress => 14 + textScale.scale(14) + textScale.scale(64);
  double get _compactProgress => 4 + textScale.scale(14) + textScale.scale(32);

  @override
  double get maxExtent => insets.top + 134 + _expandedProgress;
  @override
  double get minExtent => insets.top + 40 + _compactProgress;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = UiKitTheme.of(context);
    final fraction = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final t = MediaQuery.disableAnimationsOf(context) ? fraction : Curves.easeInOut.transform(fraction);
    double mix(double from, double to) => lerpDouble(from, to, t)!;
    final overlay = t > .55 ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light;
    final side = mix(16, 20);
    final top = insets.top;
    const finishWidth = 91.0;
    final buttonTop = mix(12, 8 + (_compactProgress - 44) / 2);
    final corners = BorderRadius.vertical(bottom: Radius.circular(28 * t));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          color: Color.lerp(theme.colors.bgMain, theme.colors.bgAccent, t),
          boxShadow: [
            BoxShadow(
              color: theme.colors.textOnAccent.withValues(alpha: .65 * t),
              offset: Offset(0, 12 * t),
              blurRadius: 30 * t,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: insets.left + side + 56 * t,
              right: insets.right + side + (finishWidth + 12) * t,
              top: top + mix(80, 8),
              child: UiKitWorkoutProgress(
                title: title,
                elapsed: elapsed,
                completedSets: completedSets,
                totalSets: totalSets,
                collapse: t,
              ),
            ),
            Positioned(
              top: top + buttonTop,
              left: insets.left + side - 16,
              right: insets.right + side - 16,
              height: 44,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: UiKitAppBar(
                  toolbarHeight: 44,
                  clipBehavior: Clip.none,
                  leadingWidth: 76,
                  onBack: onBack,
                  backButton: _backButton(theme, t),
                  actions: [
                    Center(
                      child: SizedBox(
                        width: finishWidth,
                        height: 44,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colors.bgAccent.withValues(alpha: .4 * (1 - t)),
                                blurRadius: 18 * (1 - t),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Color.lerp(theme.colors.bgAccent, theme.colors.bgSecondary, t),
                            borderRadius: BorderRadius.circular(100),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: onFinish,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'FINISH',
                                    style: TextStyle.lerp(theme.type.h4.onAccent, theme.type.h4.main, t)?.copyWith(
                                      color: Color.lerp(
                                        theme.colors.textOnAccent,
                                        theme.colors.textMain,
                                        t,
                                      )?.withValues(alpha: onFinish == null ? .5 : 1),
                                    ),
                                  ),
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
            Positioned(
              left: insets.left + side,
              right: insets.right + side,
              bottom: mix(24, 16),
              child: UiKitWorkoutScale(segments: segments, currentIndex: currentIndex, collapse: t),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backButton(UiKitThemeData theme, double collapse) => SizedBox.square(
    dimension: 44,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (collapse < 1)
          Opacity(
            opacity: 1 - collapse,
            // The header paints an opaque solid color throughout the transition.
            child: const UiKitGradientSurface(blur: false, child: SizedBox.expand()),
          ),
        Material(
          color: theme.colors.textOnAccent.withValues(alpha: .14 * collapse),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: Assets.uikit.iconActiveBack.svg(
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                Color.lerp(theme.colors.textMain, theme.colors.textOnAccent, collapse)!,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  bool shouldRebuild(WorkoutListAppBar oldDelegate) => true;
}
