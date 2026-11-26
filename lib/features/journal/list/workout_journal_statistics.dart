import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutJournalStatistics extends StatelessWidget {
  const WorkoutJournalStatistics({
    super.key,
    required this.workouts,
    required this.records,
    required this.isAvailable,
    required this.isLoading,
  });
  final List<WorkoutHistory> workouts;
  final int records;
  final bool isAvailable, isLoading;

  @override
  Widget build(BuildContext context) {
    final duration = workouts.fold(Duration.zero, (sum, w) => sum + w.duration);
    final volume = workouts.fold<num>(0, (sum, w) => sum + (w.volumeKg ?? 0));
    return WorkoutExerciseSurface(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (final (i, metric) in [
                ('${workouts.length}', 'Workouts'),
                ('${duration.inHours}', 'Hours'),
                ((volume / 1000).toStringAsFixed(1), 'Tonnes lifted'),
                ('$records', 'PRs'),
              ].indexed) ...[
                if (i > 0) VerticalDivider(width: 1, color: WorkoutColors.divider),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLoading)
                        const UiKitShimmer(child: UiKitShimmerBlock(width: 28, height: 24, radius: 4))
                      else
                        Text(isAvailable ? metric.$1 : '—', style: WorkoutText.stageTitle),
                      const SizedBox(height: 2),
                      Text(metric.$2, style: WorkoutText.skippedRounds),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Journal statistics')
Widget journalStatsPreview() =>
    const WorkoutJournalStatistics(workouts: [], records: 0, isAvailable: true, isLoading: false);
