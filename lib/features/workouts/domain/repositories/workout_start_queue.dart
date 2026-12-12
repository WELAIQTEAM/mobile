import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';

typedef StartResult = Either<StartWorkoutFailure, Workout>;

abstract interface class WorkoutStartQueue {
  Future<StartResult?> deliver(
    WorkoutStartRequest? next,
    Future<StartResult> Function(WorkoutStartRequest) send,
  );
}
