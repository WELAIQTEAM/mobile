import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_start_queue.dart';

class StartWorkoutUseCase {
  const StartWorkoutUseCase(this._workouts, this._watchSync, this._pending);
  final WorkoutStartQueue _pending;

  final WorkoutRepository _workouts;
  final WatchSync _watchSync;

  Future<Either<StartWorkoutFailure, Workout>> execute(Workout workout) async {
    if (workout is! WorkoutTemplate) return left(const StartWorkoutFailure.alreadyStarted());
    return (await _pending.deliver(WorkoutStartRequest.fromTemplate(workout), _send))!;
  }

  Future<StartResult?> recover() => _pending.deliver(null, _send);

  Future<StartResult> _send(WorkoutStartRequest request) async {
    var result = await _workouts.start(request);
    final existing = result.getFailure()?.workoutId;
    if (existing != null) {
      result = (await _workouts.getById(existing)).leftMap((failure) => StartWorkoutFailure.unknown(failure.error));
    }
    final started = result.getSuccess();
    if (started?.status == 'in_progress') unawaited(_watchSync.startWorkout(started!));
    return result;
  }
}
