import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_alternatives_failure.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

class GetCatalogExerciseAlternativesUseCase {
  const GetCatalogExerciseAlternativesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<GetCatalogExerciseAlternativesFailure, List<CatalogExerciseAlternative>>> execute(
    String exerciseId,
  ) => _repository.alternatives(exerciseId);
}
