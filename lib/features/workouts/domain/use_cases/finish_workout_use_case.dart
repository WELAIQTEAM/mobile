import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class FinishWorkoutUseCase {
  const FinishWorkoutUseCase(this._repository, [this._onFinished]);

  final void Function(Workout)? _onFinished;

  final WorkoutRepository _repository;

  Future<Either<FinishWorkoutFailure, Workout>> execute({required Workout workout}) {
    // A retry can observe the committed workout after the original response was lost.
    if (workout.status == 'finished') {
      _onFinished?.call(workout);
      return Future.value(right(workout));
    }
    final skippedPlannedExerciseIds = <String>[];
    final skippedPlannedSetIds = <String>[];
    for (final exercise in workout.plan) {
      final executions = workout.executions.where(
        (execution) => execution.plannedExerciseId == exercise.id,
      );
      if (executions.any((execution) => execution.outcome == 'skipped')) {
        continue;
      }
      final recordedSets = executions.expand((execution) => execution.sets);
      if (!recordedSets.any(
        (set) => set.outcome == WorkoutSetOutcome.performed,
      )) {
        skippedPlannedExerciseIds.add(exercise.id);
        continue;
      }
      final recordedIds = recordedSets.map((set) => set.plannedSetId).toSet();
      skippedPlannedSetIds.addAll(
        exercise.sets.where((set) => !recordedIds.contains(set.id)).map((set) => set.id),
      );
    }
    return _repository
        .finish(
          workoutId: workout.id,
          skippedPlannedExerciseIds: skippedPlannedExerciseIds,
          skippedPlannedSetIds: skippedPlannedSetIds,
        )
        .mapFailure(FinishWorkoutFailure.unknown)
        .doOn(success: _onFinished);
  }
}
