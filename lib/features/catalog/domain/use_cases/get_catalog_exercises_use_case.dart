import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercises_failure.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

class GetCatalogExercisesUseCase {
  const GetCatalogExercisesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<GetCatalogExercisesFailure, List<CatalogExerciseSummary>>>
  execute({
    String? query,
    int? categoryId,
    int? muscleId,
    String? measurementType,
    int limit = 50,
    int offset = 0,
  }) => _repository.exercises(
    query: query,
    categoryId: categoryId,
    muscleId: muscleId,
    measurementType: measurementType,
    limit: limit,
    offset: offset,
  );
}
