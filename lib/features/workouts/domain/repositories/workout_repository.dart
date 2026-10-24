import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

abstract class WorkoutRepository {
  Future<Either<WorkoutFailure, List<WorkoutSummary>>> list({
    String? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  });

  Future<Either<WorkoutFailure, Workout>> getById(String id);
  Future<Either<WorkoutFailure, Workout>> create({
    required String title,
    DateTime? scheduledDate,
  });
  Future<Either<WorkoutFailure, Workout>> start(String id);
}
