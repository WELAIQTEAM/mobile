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
  Future<Either<dynamic, Exercise>> exercise(String exerciseId) => _api.get(
    services: ApiServices.exercises,
    method: '/${Uri.encodeComponent(exerciseId)}',
    mappingFunc: ExerciseJsonMapper.exercise,
    errorMappingFunc: (error) => error,
    httpErrorMappingFunc: (error) => error,
  );

  @override
  Future<Either<dynamic, List<CatalogMuscle>>> muscles() => _api.get(
    services: ApiServices.catalog,
    method: '/muscles',
    mappingFunc: CatalogMuscleJsonMapper.mapList,
    errorMappingFunc: (error) => error,
    httpErrorMappingFunc: (error) => error,
  );

  @override
  Future<Either<dynamic, List<CatalogCategory>>> categories() => _api.get(
    services: ApiServices.catalog,
    method: '/exercise-categories',
    mappingFunc: CatalogCategoryJsonMapper.mapList,
    errorMappingFunc: (error) => error,
    httpErrorMappingFunc: (error) => error,
  );

  @override
  Future<Either<dynamic, List<CatalogExerciseSummary>>> exercises({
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
    errorMappingFunc: (error) => error,
    httpErrorMappingFunc: (error) => error,
  );

  @override
  Future<Either<dynamic, List<CatalogExerciseAlternative>>> alternatives(
    String exerciseId,
  ) => _api.get(
    services: ApiServices.exercises,
    method: '/${Uri.encodeComponent(exerciseId)}/alternatives',
    mappingFunc: CatalogExerciseAlternativeJsonMapper.mapList,
    errorMappingFunc: (error) => error,
    httpErrorMappingFunc: (error) => error,
  );

}
