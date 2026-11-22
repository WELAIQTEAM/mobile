import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_alternatives_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercises_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_categories_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_failure.dart';
import 'package:fitai/features/workouts/data/mappers/exercise_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/catalog/data/mappers/catalog_muscle_json_mapper.dart';
import 'package:fitai/features/catalog/data/mappers/catalog_category_json_mapper.dart';
import 'package:fitai/features/catalog/data/mappers/catalog_exercise_summary_json_mapper.dart';
import 'package:fitai/features/catalog/data/mappers/catalog_exercise_alternative_json_mapper.dart';
import 'package:fitai/features/catalog/data/models/catalog_requests.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

class DioCatalogRepository implements CatalogRepository {
  const DioCatalogRepository(this._api);
  final DioService _api;

  @override
  Future<Either<GetCatalogExerciseFailure, Exercise>> exercise(
    String exerciseId,
  ) => _api.get(
    services: ApiServices.exercises,
    method: '/${Uri.encodeComponent(exerciseId)}',
    mappingFunc: ExerciseJsonMapper.exercise,
    errorMappingFunc: (error) => GetCatalogExerciseFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetCatalogExerciseFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> muscles() => _api.get(
    services: ApiServices.catalog,
    method: '/muscles',
    mappingFunc: CatalogMuscleJsonMapper.mapList,
    errorMappingFunc: (error) => GetCatalogMusclesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetCatalogMusclesFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<GetCatalogCategoriesFailure, List<CatalogCategory>>> categories() => _api.get(
    services: ApiServices.catalog,
    method: '/exercise-categories',
    mappingFunc: CatalogCategoryJsonMapper.mapList,
    errorMappingFunc: (error) => GetCatalogCategoriesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetCatalogCategoriesFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<GetCatalogExercisesFailure, List<CatalogExerciseSummary>>> exercises({
    String? query,
    int? categoryId,
    int? muscleId,
    String? measurementType,
    int limit = 50,
    int offset = 0,
  }) => _api.get(
    services: ApiServices.exercises,
    method: '',
    query: ListExercisesQuery(
      query: query,
      categoryId: categoryId,
      muscleId: muscleId,
      measurementType: measurementType,
      limit: limit,
      offset: offset,
    ),
    mappingFunc: CatalogExerciseSummaryJsonMapper.mapList,
    errorMappingFunc: (error) => GetCatalogExercisesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetCatalogExercisesFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<GetCatalogExerciseAlternativesFailure, List<CatalogExerciseAlternative>>> alternatives(
    String exerciseId,
  ) => _api.get(
    services: ApiServices.exercises,
    method: '/${Uri.encodeComponent(exerciseId)}/alternatives',
    mappingFunc: CatalogExerciseAlternativeJsonMapper.mapList,
    errorMappingFunc: (error) => GetCatalogExerciseAlternativesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetCatalogExerciseAlternativesFailure.unknown(mapApiError(error)),
  );
}
