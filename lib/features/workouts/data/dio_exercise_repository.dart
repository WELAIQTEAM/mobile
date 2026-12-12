import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/workouts/data/mappers/exercise_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_exercise_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';

class DioExerciseRepository implements ExerciseRepository {
  const DioExerciseRepository(this._api);

  final DioService _api;

  @override
  Future<Either<GetExerciseByIdFailure, Exercise>> getById(String id) => _api.get(
    services: ApiServices.exercises,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: ExerciseJsonMapper.exercise,
    errorMappingFunc: (error) => GetExerciseByIdFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetExerciseByIdFailure.unknown(mapApiError(error)),
  );
}
