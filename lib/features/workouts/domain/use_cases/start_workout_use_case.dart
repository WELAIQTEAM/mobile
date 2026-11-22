import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class StartWorkoutUseCase {
  const StartWorkoutUseCase(this._workouts, this._watchSync);

  final WorkoutRepository _workouts;
  final WatchSync _watchSync;

  Future<Either<StartWorkoutFailure, Workout>> execute(Workout workout) {
    if (workout.status != 'scheduled') {
      return Future.value(
        failure(const StartWorkoutFailure.alreadyStarted()),
      );
    }
    return _workouts
        .start(workout.id)
        .doOn(
          success: (started) => unawaited(_watchSync.startWorkout(started)),
        )
        .mapFailure(StartWorkoutFailure.unknown);
  }
}
