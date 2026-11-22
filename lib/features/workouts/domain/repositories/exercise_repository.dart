import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/core/domain/model/api_error.dart';

abstract class ExerciseRepository {
  Future<Either<ApiError, Exercise>> getById(String id);
}
