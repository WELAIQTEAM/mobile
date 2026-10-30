import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_failure.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

class GetCatalogExerciseUseCase {
  const GetCatalogExerciseUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<GetCatalogExerciseFailure, Exercise>> execute(
    String exerciseId,
  ) => _repository.exercise(exerciseId);
}
