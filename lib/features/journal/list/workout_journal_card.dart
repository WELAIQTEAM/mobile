import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutJournalCard extends StatelessWidget {
  const WorkoutJournalCard({super.key, required this.workout, required this.onTap});
  final WorkoutHistory workout;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final entries = [...workout.exercises]
      ..sort((a, b) => (a.position ?? 0x7fffffff).compareTo(b.position ?? 0x7fffffff));
    final sets = entries.expand((e) => e.sets);
    final done = sets.where((s) => s.outcome == WorkoutSetOutcome.performed).length;
    final images = muscleImagesForIds(workout.muscleIdsByEngagement.take(2));
    return WorkoutExerciseSurface(
      radius: 24,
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
                        Text(journalEditorDate(workout.startedAt).toUpperCase(), style: WorkoutText.overviewEyebrow),
                        const SizedBox(height: 2),
                        Text(workout.title.toUpperCase(), style: WorkoutText.journalTitle),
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
                      blur: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Text(label, style: WorkoutText.pillLabel),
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
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: WorkoutColors.black.withValues(alpha: .3),
                          gradient: RadialGradient(
                            center: const Alignment(.45, .2),
                            radius: .55,
                            colors: [
                              WorkoutColors.accent.withValues(alpha: .13),
                              WorkoutColors.black.withValues(alpha: .3),
                            ],
                          ),
                        ),
                        child: SizedBox(
                          width: 96,
                          height: 112,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              for (final (i, image) in images.indexed)
                                Transform.translate(
                                  offset: Offset(
                                    images.length == 1
                                        ? 0
                                        : i == 0
                                        ? -22
                                        : 22,
                                    0,
                                  ),
                                  child: Image(
                                    image: image,
                                    width: 56,
                                    height: 91,
                                    fit: BoxFit.cover,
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
                        for (final e in entries.take(3)) Text(e.name ?? 'Exercise', style: WorkoutText.restCardTitle),
                        if (entries.length > 3) Text('+${entries.length - 3} more', style: WorkoutText.caption),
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

@Preview(name: 'Workout history entry')
Widget journalCardPreview() => WorkoutJournalCard(
  workout: WorkoutHistory(
    id: 'preview',
    title: 'Legs & glutes',
    startedAt: DateTime(2026, 11, 20, 10),
    finishedAt: DateTime(2026, 11, 20, 10, 52),
    exercises: const [
      WorkoutHistoryExercise(
        id: 'deadlift',
        name: 'Romanian deadlift',
        outcome: WorkoutHistoryExerciseOutcome.performed,
        sets: [],
      ),
    ],
  ),
  onTap: () {},
);
