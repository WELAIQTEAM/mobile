import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

abstract interface class ExerciseVideoRepository {
  Future<Either<WorkoutFailure, Unit>> open(String url);
}
