import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

enum WorkoutSegmentState { waiting, partial, highlighted }

class UiKitWorkoutScale extends StatelessWidget {
  const UiKitWorkoutScale({super.key, required this.segments});
  final List<WorkoutSegmentState> segments;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    if (segments.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (_, box) {
        final gap = (box.maxWidth / (2 * segments.length)).clamp(0.0, 4.0).toDouble();
        return Row(
          spacing: gap,
          children: [
            for (final state in segments)
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: switch (state) {
                      WorkoutSegmentState.highlighted => theme.accent,
                      WorkoutSegmentState.partial => theme.accent.withValues(alpha: .28),
                      WorkoutSegmentState.waiting => theme.textPrimary.withValues(alpha: .16),
                    },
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
  });
  final String title, elapsed, setsLabel;
  final int completedSets, totalSets;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final text = theme.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: 12,
          children: [
            Container(
              decoration: BoxDecoration(
                color: theme.accent.withValues(alpha: .16),
                border: Border.all(color: theme.accent.withValues(alpha: .45)),
                borderRadius: BorderRadius.circular(100),
              ),
              padding: const EdgeInsets.only(left: 10, right: 12, top: 6, bottom: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.accent,
                      boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: .9), blurRadius: 6)],
                    ),
                  ),
                  Text('IN PROGRESS', style: text.workoutDay),
                ],
              ),
            ),
            Expanded(child: Text(title.toUpperCase(), style: text.workoutProgressTitle)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(elapsed, style: text.workoutElapsed),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('$completedSets', style: text.workoutSetsDone),
                        Text('/ $totalSets', style: text.workoutSetsTotal),
                      ],
                    ),
                    Text(setsLabel, style: text.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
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
