import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class StartWorkoutUseCase {
  const StartWorkoutUseCase(this._workouts, this._watchSync);

  final WorkoutRepository _workouts;
  final WatchSync _watchSync;

  Future<Either<WorkoutFailure, Workout>> execute(Workout workout) {
    if (workout.status != 'scheduled') {
      return Future.value(
        failure(const WorkoutFailure(WorkoutFailureType.alreadyStarted)),
      );
    }
    return _workouts
        .start(workout.id)
        .doOn(
          success: (started) => unawaited(_watchSync.startWorkout(started)),
        );
  }
}
