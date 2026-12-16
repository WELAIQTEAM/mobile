import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_finish_decision.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class FinishWorkoutUseCase {
  const FinishWorkoutUseCase(this._repository, [this._onFinished]);

  final void Function(Workout)? _onFinished;

  final WorkoutRepository _repository;

  Future<Either<FinishWorkoutFailure, Workout>> execute(WorkoutReadyToFinish ready) {
    final workout = ready.workout;
    // A retry can observe the committed workout after the original response was lost.
    if (workout.status == 'finished') {
      _onFinished?.call(workout);
      return Future.value(right(workout));
    }
    return _repository
        .finish(
          workoutId: workout.id,
          skippedPlannedExerciseIds: ready.skippedPlannedExerciseIds,
          skippedPlannedSetIds: ready.skippedPlannedSetIds,
        )
        .doOn(success: _onFinished);
  }
}
