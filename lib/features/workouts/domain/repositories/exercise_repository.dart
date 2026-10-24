import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

abstract class ExerciseRepository {
  Future<Either<WorkoutFailure, Exercise>> getById(String id);
}
