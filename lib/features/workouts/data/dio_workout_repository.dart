import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/data/workout_json_mapper.dart';

class DioWorkoutRepository implements WorkoutRepository {
  const DioWorkoutRepository(this._api);

  final DioService _api;

  @override
  Future<Either<WorkoutFailure, List<WorkoutSummary>>> list({
    String? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  }) => _api.get(
    services: ApiServices.workouts,
    method: '',
    query: {
      'status': ?status,
      if (scheduledFrom != null) 'scheduled_from': _date(scheduledFrom),
      if (scheduledTo != null) 'scheduled_to': _date(scheduledTo),
      'limit': limit,
      'offset': offset,
    },
    mappingFunc: (data) =>
        jsonArray(data).map(WorkoutJsonMapper.summary).toList(growable: false),
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.listWorkouts, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.listWorkouts, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> getById(String id) => _api.get(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: WorkoutJsonMapper.workout,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.loadWorkout, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.loadWorkout, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> create({
    required String title,
    DateTime? scheduledDate,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '',
    data: {
      'title': title,
      'scheduled_date': scheduledDate == null ? null : _date(scheduledDate),
      'start_now': false,
    },
    mappingFunc: WorkoutJsonMapper.workout,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.createWorkout, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.createWorkout, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> start(String id) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(id)}/start',
    mappingFunc: WorkoutJsonMapper.workout,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.startWorkout, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.startWorkout, error),
  );

  String _date(DateTime date) => date.toIso8601String().split('T').first;
}
