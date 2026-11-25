import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutJournalCard extends StatelessWidget {
  const WorkoutJournalCard({super.key, required this.workout, required this.onTap});
  final WorkoutHistory workout;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final entries = [...workout.exercises]
      ..sort((a, b) => (a.position ?? 0x7fffffff).compareTo(b.position ?? 0x7fffffff));
    final sets = entries.expand((e) => e.sets);
    final done = sets.where((s) => s.outcome == WorkoutSetOutcome.performed).length;
    final images = muscleImagesForIds(workout.muscleIdsByEngagement.take(2));
    return UiKitGradientSurface(
      radius: 24,
      panel: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(journalEditorDate(workout.startedAt).toUpperCase(), style: t.text.videoEyebrow),
                        const SizedBox(height: 2),
                        Text(workout.title.toUpperCase(), style: t.text.completedWorkoutTitle),
                      ],
                    ),
                  ),
                  Assets.uikit.iconWorkoutChevron.svg(width: 20, height: 20),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final label in [
                    '${workout.duration.inMinutes} min',
                    if (workout.volumeKg case final kg?) '${journalMetricNumber(kg)} kg',
                    '$done/${sets.length} sets',
                  ])
                    UiKitGradientSurface(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Text(label, style: t.text.videoChipLabel),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (images.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: ColoredBox(
                        color: t.workoutHeaderSurface,
                        child: SizedBox(
                          width: 96,
                          height: 112,
                          child: Row(
                            children: [
                              for (final image in images)
                                Expanded(
                                  child: Image(
                                    image: image,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        for (final e in entries.take(3)) Text(e.name ?? 'Exercise', style: t.text.completionBody),
                        if (entries.length > 3) Text('+${entries.length - 3} more', style: t.text.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
