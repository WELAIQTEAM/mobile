import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/journal/data/mappers/workout_history_json_mapper.dart';
import 'package:fitai/features/journal/data/models/workout_history_query.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';

class DioWorkoutHistoryRepository implements WorkoutHistoryRepository {
  const DioWorkoutHistoryRepository(this._api);

  final DioService _api;

  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> list({
    required int startedFromMs,
    required int startedToMs,
    int limit = 100,
    int offset = 0,
  }) => _api.get(
    services: ApiServices.workoutHistory,
    method: '',
    query: WorkoutHistoryQuery(
      startedFromMs: startedFromMs,
      startedToMs: startedToMs,
      limit: limit,
      offset: offset,
    ),
    mappingFunc: WorkoutHistoryJsonMapper.mapList,
    errorMappingFunc: (error) => LoadWorkoutHistoryFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => error.statusCode == 422
        ? LoadWorkoutHistoryFailure.invalidQuery(mapApiError(error))
        : LoadWorkoutHistoryFailure.unknown(mapApiError(error)),
  );
}
