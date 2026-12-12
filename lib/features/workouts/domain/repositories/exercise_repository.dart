import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_exercise_by_id_failure.dart';

abstract class ExerciseRepository {
  Future<Either<GetExerciseByIdFailure, Exercise>> getById(String id);
}
