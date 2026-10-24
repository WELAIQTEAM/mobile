import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class StartWorkoutUseCase {
  const StartWorkoutUseCase(this._workouts);

  final WorkoutRepository _workouts;

  Future<Either<WorkoutFailure, Workout>> execute(Workout workout) {
    if (workout.status != 'scheduled') {
      return Future.value(
        failure(const WorkoutFailure(WorkoutFailureType.alreadyStarted)),
      );
    }
    return _workouts.start(workout.id);
  }
}
