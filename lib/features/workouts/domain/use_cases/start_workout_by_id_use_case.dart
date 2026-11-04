import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class StartWorkoutByIdUseCase {
  const StartWorkoutByIdUseCase(this._repository, this._watchSync);

  final WorkoutRepository _repository;
  final WatchSync _watchSync;

  Future<Either<StartWorkoutByIdFailure, Workout>> execute(String id) => _repository
      .start(id)
      .doOn(
        success: (started) => unawaited(_watchSync.startWorkout(started)),
      )
      .mapFailure(StartWorkoutByIdFailure.unknown);
}
