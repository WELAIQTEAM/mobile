import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_exercise_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';

class GetExerciseByIdUseCase {
  const GetExerciseByIdUseCase(this._repository);

  final ExerciseRepository _repository;

  Future<Either<GetExerciseByIdFailure, Exercise>> execute(String id) =>
      _repository.getById(id).mapFailure(GetExerciseByIdFailure.unknown);
}
