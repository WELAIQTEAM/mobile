import 'dart:ui' show lerpDouble;

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

enum WorkoutSegmentState { waiting, partial, highlighted }

class UiKitWorkoutScale extends StatelessWidget {
  const UiKitWorkoutScale({super.key, required this.segments, this.collapse = 0, this.currentIndex});
  final List<WorkoutSegmentState> segments;
  final double collapse;
  final int? currentIndex;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    if (segments.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (_, box) {
        final gap = (box.maxWidth / (2 * segments.length)).clamp(0.0, 4.0 - collapse).toDouble();
        return Row(
          spacing: gap,
          children: [
            for (var i = 0; i < segments.length; i++)
              Expanded(
                child: Container(
                  height: 6 - 2 * collapse,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: Color.lerp(
                      switch (segments[i]) {
                        WorkoutSegmentState.highlighted => theme.colors.bgAccent,
                        WorkoutSegmentState.partial => theme.colors.bgAccentSubtle,
                        WorkoutSegmentState.waiting => theme.colors.bgControlStrong,
                      },
                      segments[i] == WorkoutSegmentState.waiting
                          ? theme.colors.textOnAccent.withValues(alpha: .18)
                          : theme.colors.textOnAccent,
                      collapse,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class UiKitWorkoutProgress extends StatelessWidget {
  const UiKitWorkoutProgress({
    super.key,
    required this.title,
    required this.elapsed,
    required this.completedSets,
    required this.totalSets,
    this.setsLabel = 'sets done',
    this.collapse = 0,
  });
  final String title, setsLabel;
  final Widget elapsed;
  final int completedSets, totalSets;
  final double collapse;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final t = collapse;
    final ink = theme.colors.textOnAccent;
    final eyebrow = TextStyle.lerp(theme.type.overline.accent, theme.type.overline.onAccent, t);
    final status = Container(
      decoration: BoxDecoration(
        color: Color.lerp(theme.colors.bgAccentSubtle, theme.transparent, t),
        border: Border.all(color: Color.lerp(theme.colors.borderAccent, theme.transparent, t)!),
        borderRadius: BorderRadius.circular(100),
      ),
      padding: EdgeInsets.only(left: 8 * (1 - t), right: 12 * (1 - t), top: 4 * (1 - t), bottom: 4 * (1 - t)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4 + 2 * t,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(theme.colors.textAccent, ink, t),
              boxShadow: [BoxShadow(color: Color.lerp(theme.accentGlow.color, theme.transparent, t)!, blurRadius: 6)],
            ),
          ),
          Text('IN PROGRESS', style: eyebrow),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final scale = MediaQuery.textScalerOf(context);
        final height = lerpDouble(14 + scale.scale(14) + scale.scale(64), 4 + scale.scale(14) + scale.scale(32), t)!;
        return SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Row(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: bounds.maxWidth * (.8 + .2 * t) - 12 * (1 - t)),
                      child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: status),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: (bounds.maxWidth * .22) * (1 - t),
                bottom: 0,
                child: Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            DefaultTextStyle.merge(
                              style: TextStyle.lerp(
                                theme.type.programHero.main,
                                theme.type.h2.onAccent,
                                t,
                              ),
                              child: elapsed,
                            ),
                            if (t > 0)
                              Opacity(
                                opacity: t,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10 * t),
                                  child: Text(
                                    '$completedSets / $totalSets sets',
                                    style: theme.type.caption.onAccent,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (t < 1)
                Positioned(
                  right: 0,
                  bottom: 4,
                  child: Opacity(
                    opacity: (1 - 2 * t).clamp(0, 1).toDouble(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 2,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('$completedSets', style: theme.type.h2.accent),
                            Text('/ $totalSets', style: theme.type.h4.secondary),
                          ],
                        ),
                        Text(setsLabel, style: theme.type.caption.secondary),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

@Preview(name: 'Workout progress')
Widget uiKitWorkoutProgressPreview() => const SizedBox(
  width: 361,
  child: UiKitWorkoutProgress(title: 'Legs & glutes', elapsed: Text('18:24'), completedSets: 5, totalSets: 17),
);

@Preview(name: 'Exercise progress')
Widget uiKitWorkoutScalePreview() => const UiKitWorkoutScale(segments: WorkoutSegmentState.values);
