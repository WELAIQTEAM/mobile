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

  @override
  Future<Either<WorkoutFailure, String>> selectExercise({
    required String workoutId,
    required String plannedExerciseId,
    required String actualExerciseId,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions',
    data: {
      'planned_exercise_id': plannedExerciseId,
      'actual_exercise_id': actualExerciseId,
    },
    mappingFunc: _workoutId,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.selectExercise, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.selectExercise, error),
  );

  @override
  Future<Either<WorkoutFailure, String>> recordSet({
    required String workoutId,
    required String executionId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
  }) => _api.post(
    services: ApiServices.workouts,
    method:
        '/${Uri.encodeComponent(workoutId)}/exercise-executions/${Uri.encodeComponent(executionId)}/sets',
    data: _setRequest(
      outcome: outcome,
      plannedSetId: plannedSetId,
      kind: kind,
      repetitions: repetitions,
      weightKg: weightKg,
      durationSec: durationSec,
      distanceM: distanceM,
    ),
    mappingFunc: _workoutId,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.recordSet, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.recordSet, error),
  );

  @override
  Future<Either<WorkoutFailure, String>> updateSet({
    required String workoutId,
    required String setId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
  }) => _api.put(
    services: ApiServices.workouts,
    method:
        '/${Uri.encodeComponent(workoutId)}/set-executions/${Uri.encodeComponent(setId)}',
    data: _setRequest(
      outcome: outcome,
      plannedSetId: plannedSetId,
      kind: kind,
      repetitions: repetitions,
      weightKg: weightKg,
      durationSec: durationSec,
      distanceM: distanceM,
    ),
    mappingFunc: _workoutId,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.updateSet, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.updateSet, error),
  );

  @override
  Future<Either<WorkoutFailure, Unit>> deleteSet({
    required String workoutId,
    required String setId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method:
        '/${Uri.encodeComponent(workoutId)}/set-executions/${Uri.encodeComponent(setId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.deleteSet, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.deleteSet, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/finish',
    data: {
      'confirm_skips': true,
      'skip_planned_exercise_ids': skippedPlannedExerciseIds,
      'skip_planned_set_ids': skippedPlannedSetIds,
    },
    mappingFunc: WorkoutJsonMapper.workout,
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.finishWorkout, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.finishWorkout, error),
  );

  String _workoutId(Object? data) => requiredString(jsonObject(data), 'id');

  Map<String, Object> _setRequest({
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
  }) => {
    'outcome': outcome.name,
    if (plannedSetId != null) 'planned_set_id': plannedSetId,
    'set_kind': kind,
    if (repetitions != null) 'reps': repetitions,
    if (weightKg != null) 'weight_kg': weightKg,
    if (durationSec != null) 'duration_sec': durationSec,
    if (distanceM != null) 'distance_m': distanceM,
  };

  String _date(DateTime date) => date.toIso8601String().split('T').first;
}
