import 'package:fitai/features/workouts/domain/model/workout_finish_decision.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';

class PrepareWorkoutFinishUseCase {
  const PrepareWorkoutFinishUseCase(this._resolveProgressUseCase);

  final ResolveWorkoutProgressUseCase _resolveProgressUseCase;

  WorkoutFinishDecision execute({
    required WorkoutOverviewContent content,
    required WorkoutFinishMode mode,
  }) {
    final workout = content.workout;
    if (workout.status == 'finished') return WorkoutReadyToFinish(workout);

    if (mode == WorkoutFinishMode.requireComplete) {
      final resume = _resolveProgressUseCase.resume(exercises: content.exercises, workout: workout);
      if (resume != null) return WorkoutHasRemainingSets(resume);
    }

    // Completion covers the entire plan, including warm-ups outside sessionSets.
    final skippedExercises = <String>[];
    final skippedSets = <String>[];
    var unlogged = 0;
    for (final exercise in workout.plan) {
      final executions = workout.executions.where((row) => row.plannedExerciseId == exercise.id);
      if (executions.any((row) => row.outcome == 'skipped')) continue;

      final recorded = <String>{};
      var performed = false;
      for (final row in executions) {
        for (final set in row.sets) {
          if (set.outcome == WorkoutSetOutcome.performed) performed = true;
          if (set.plannedSetId case final id?) recorded.add(id);
        }
      }
      if (!performed) skippedExercises.add(exercise.id);
      for (final set in exercise.sets) {
        if (recorded.contains(set.id)) continue;
        unlogged++;
        if (performed) skippedSets.add(set.id);
      }
    }

    final ready = WorkoutReadyToFinish(
      workout,
      skippedPlannedExerciseIds: skippedExercises,
      skippedPlannedSetIds: skippedSets,
    );
    if (mode == WorkoutFinishMode.allowIncomplete && unlogged > 0) {
      return WorkoutNeedsConfirmation(unlogged, ready);
    }
    return ready;
  }
}
