import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/journal/details/journal_share_view.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:flutter/material.dart';

Widget savedWorkoutScene({VoidCallback? onDone}) {
  final start = DateTime(2024, 12, 10, 10);
  final state = WorkoutJournalDetailsPresentationViewState(
    personalBests: 2,
    programs: [
      TrainingProgram(
        id: 'p',
        title: 'Strength',
        status: 'active',
        startDate: DateTime(2024, 12, 9),
        durationWeeks: 12,
        phases: const [(title: 'Adaptation', durationWeeks: 4)],
        weekdays: const [1, 3, 5],
        counts: (total: 36, finished: 1),
      ),
    ],
    workout: Workout(
      templateId: 't',
      id: 'saved',
      programId: 'p',
      title: 'Legs & glutes',
      status: 'finished',
      plan: const [],
      startedAt: start,
      finishedAt: start.add(const Duration(minutes: 52, seconds: 18)),
      executions: [
        WorkoutExerciseExecution(
          id: 'exercise',
          plannedExerciseId: null,
          actualExerciseId: 'squat',
          outcome: 'performed',
          sets: [
            for (var i = 0; i < 17; i++)
              WorkoutSetExecution(
                id: 'set-$i',
                plannedSetId: null,
                outcome: i < 15 ? WorkoutSetOutcome.performed : WorkoutSetOutcome.skipped,
                kind: 'working',
                repetitions: i == 14 ? 13 : 10,
                weightKg: i < 11 ? 60 : 0,
              ),
          ],
        ),
      ],
    ),
  );
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
      child: Theme(
        data: fitTheme(),
        child: JournalShareView(state: state, onDone: onDone ?? () {}, onError: (_) {}),
      ),
    ),
  );
}
