import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/features/progress/data/progress_json_mapper.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_progress_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';

class _ProgressQuery implements Jsonable {
  const _ProgressQuery(this.period, {this.cursor, this.paged = false});
  final ProgressPeriod period;
  final String? cursor;
  final bool paged;
  @override
  Map<String, dynamic> toJson() => {
    'period': period.apiValue,
    if (paged) 'limit': 20,
    if (cursor != null) 'cursor': cursor,
  };
}

class DioProgressRepository implements ProgressRepository {
  const DioProgressRepository(this._api);
  final DioService _api;

  @override
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> summary(ProgressPeriod period) => _api.get(
    services: ApiServices.progress,
    method: '/summary',
    query: _ProgressQuery(period),
    mappingFunc: ProgressJsonMapper.summary,
    errorMappingFunc: (error) => LoadProgressSummaryFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => LoadProgressSummaryFailure.unknown(mapApiError(error)),
  );
  @override
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  }) => _api.get(
    services: ApiServices.progress,
    method: '/exercises',
    query: _ProgressQuery(period, cursor: cursor, paged: true),
    mappingFunc: ProgressJsonMapper.exercises,
    errorMappingFunc: (error) => ListProgressExercisesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ListProgressExercisesFailure.unknown(mapApiError(error)),
  );
  @override
  Future<Either<LoadExerciseProgressFailure, ExerciseProgressDetails>> details(
    String exerciseId,
    ProgressPeriod period,
  ) => _api.get(
    services: ApiServices.progress,
    method: '/exercises/${Uri.encodeComponent(exerciseId)}',
    query: _ProgressQuery(period),
    mappingFunc: ProgressJsonMapper.details,
    errorMappingFunc: (error) => LoadExerciseProgressFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => LoadExerciseProgressFailure.unknown(mapApiError(error)),
  );
  @override
  Future<Either<ListExerciseProgressSetsFailure, ProgressPageData<ProgressSet>>> sets(
    String exerciseId,
    ProgressPeriod period, {
    String? cursor,
  }) => _api.get(
    services: ApiServices.progress,
    method: '/exercises/${Uri.encodeComponent(exerciseId)}/sets',
    query: _ProgressQuery(period, cursor: cursor, paged: true),
    mappingFunc: ProgressJsonMapper.sets,
    errorMappingFunc: (error) => ListExerciseProgressSetsFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ListExerciseProgressSetsFailure.unknown(mapApiError(error)),
  );
}
