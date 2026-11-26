import 'dart:ui' show lerpDouble;
import 'package:fitai/uikit/theme/workout_design.dart';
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
                    boxShadow: i == currentIndex && segments[i] == WorkoutSegmentState.highlighted
                        ? [BoxShadow(color: WorkoutColors.accent.withValues(alpha: .6 * (1 - collapse)), blurRadius: 8)]
                        : null,
                    color: Color.lerp(
                      switch (segments[i]) {
                        WorkoutSegmentState.highlighted => WorkoutColors.accent,
                        WorkoutSegmentState.partial => WorkoutColors.accent.withValues(alpha: .28),
                        WorkoutSegmentState.waiting => WorkoutColors.white.withValues(alpha: .16),
                      },
                      WorkoutColors.compactInk.withValues(
                        alpha: i == currentIndex
                            ? 1
                            : segments[i] == WorkoutSegmentState.waiting
                            ? .18
                            : .85,
                      ),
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
  final String title, elapsed, setsLabel;
  final int completedSets, totalSets;
  final double collapse;

  @override
  Widget build(BuildContext context) {
    final t = collapse;
    final ink = WorkoutColors.compactInk;
    final eyebrow = Color.lerp(WorkoutColors.accent, ink.withValues(alpha: .72), t)!;
    final status = Container(
      decoration: BoxDecoration(
        color: WorkoutColors.accent.withValues(alpha: .16 * (1 - t)),
        border: Border.all(color: WorkoutColors.accent.withValues(alpha: .45 * (1 - t))),
        borderRadius: BorderRadius.circular(100),
      ),
      padding: EdgeInsets.only(left: 10 * (1 - t), right: 12 * (1 - t), top: 6 * (1 - t), bottom: 6 * (1 - t)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(WorkoutColors.accent, ink, t),
              boxShadow: [BoxShadow(color: WorkoutColors.accent.withValues(alpha: .9 * (1 - t)), blurRadius: 6)],
            ),
          ),
          Text('IN PROGRESS', style: WorkoutText.workoutDay.copyWith(color: eyebrow)),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final scale = MediaQuery.textScalerOf(context);
        final height = lerpDouble(18 + scale.scale(15) + scale.scale(64), 4 + scale.scale(15) + scale.scale(38), t)!;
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
                    if (t < 1) ...[
                      SizedBox(width: 12 * (1 - t)),
                      Expanded(
                        child: Opacity(
                          opacity: 1 - t,
                          child: Text(
                            title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WorkoutText.progressTitle,
                          ),
                        ),
                      ),
                    ],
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
                            Text(
                              elapsed,
                              style: TextStyle.lerp(
                                WorkoutText.programTitle,
                                WorkoutText.sectionTitle.copyWith(color: ink),
                                t,
                              ),
                            ),
                            if (t > 0)
                              Opacity(
                                opacity: t,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10 * t),
                                  child: Text(
                                    '$completedSets / $totalSets sets',
                                    style: WorkoutText.pillLabel.copyWith(color: ink.withValues(alpha: .72)),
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
                            Text('$completedSets', style: WorkoutText.setsDone),
                            Text('/ $totalSets', style: WorkoutText.setsTotal),
                          ],
                        ),
                        Text(setsLabel, style: WorkoutText.caption),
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
  child: UiKitWorkoutProgress(title: 'Legs & glutes', elapsed: '18:24', completedSets: 5, totalSets: 17),
);

@Preview(name: 'Exercise progress')
Widget uiKitWorkoutScalePreview() => const UiKitWorkoutScale(segments: WorkoutSegmentState.values);
