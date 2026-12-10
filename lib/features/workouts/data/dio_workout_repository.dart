import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_completion_preview_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/change_selected_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/cancel_workout_exercise_selection_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_skipped_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/skip_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_execution_notes_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_workout_finish_time_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_workout_plan_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_rest_seconds_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/remove_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_metadata_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/data/mappers/planned_exercise_request_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/set_execution_request_mapper.dart';
import 'package:fitai/features/workouts/data/models/workouts_requests.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' show Options;

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/completion_preview.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/data/mappers/completion_preview_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_id_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_json_mapper.dart';

class DioWorkoutRepository implements WorkoutRepository {
  const DioWorkoutRepository(this._api);

  final DioService _api;

  @override
  Future<Either<ListWorkoutsFailure, List<Workout>>> list({
    String? programId,
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    WorkoutListSort? sort,
    int limit = 50,
    int offset = 0,
  }) => _api.get(
    services: ApiServices.workouts,
    method: '',
    query: ListWorkoutsQuery(
      programId: programId,
      status: status,
      scheduledFrom: scheduledFrom,
      scheduledTo: scheduledTo,
      sort: sort,
      limit: limit,
      offset: offset,
    ),
    mappingFunc: WorkoutJsonMapper.mapList,
    errorMappingFunc: (error) => ListWorkoutsFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => error.code == 'workout.sort.invalid'
        ? ListWorkoutsFailure.invalidSort(mapApiError(error))
        : ListWorkoutsFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<ApiError, Workout>> getById(
    String id,
  ) => _api.get(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<UpdateRestSecondsFailure, Workout>> updateRestSeconds({
    required String workoutId,
    required String plannedExerciseId,
    required int restSeconds,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}/rest',
    data: UpdateRestSecondsRequest(restSeconds),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => UpdateRestSecondsFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => UpdateRestSecondsFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<StartWorkoutFailure, Workout>> start(WorkoutStartRequest request) => _api.post(
    services: ApiServices.workouts,
    method: '',
    data: request,
    options: Options(headers: {'Idempotency-Key': request.key}),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (cause) => StartWorkoutFailure.unknown(mapApiError(cause)),
    httpErrorMappingFunc: (cause) {
      final error = mapApiError(cause);
      final id = error.meta['workoutId'];
      return switch ((error.statusCode, error.code)) {
        (409, 'workout.already_in_progress') when id != null && _uuid.hasMatch(id) => StartWorkoutFailure.inProgress(
          error,
          id,
        ),
        (404, 'template.not_found') => StartWorkoutFailure.missingTemplate(error),
        (409, 'program.state.conflict') => StartWorkoutFailure.programState(error),
        (422, 'program.date.invalid') => StartWorkoutFailure.programDate(error),
        (409, 'workout.start.key.conflict') => StartWorkoutFailure.keyConflict(error),
        (
          422,
          'workout.start.replacements.invalid' ||
              'workout.start.supersets.invalid' ||
              'workout.start.detach.invalid' ||
              'workout.exercise_order.invalid' ||
              'workout.exercise_order.superset' ||
              'workout.target.measurement_type',
        ) =>
          StartWorkoutFailure.invalidEdits(error),
        _ => StartWorkoutFailure.unknown(
          error,
          keepPending:
              error.statusCode == null || error.statusCode! >= 500 || const {401, 408, 429}.contains(error.statusCode),
        ),
      };
    },
  );

  static final _uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

  @override
  Future<Either<ApiError, String>> recordSet({
    required String workoutId,
    required String plannedExerciseId,
    String? actualExerciseId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
    int? startedAtMs,
    int? finishedAtMs,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}/sets',
    data: RecordPlannedSetRequest(
      actualExerciseId: actualExerciseId,
      set: SetExecutionRequest(
        outcome: outcome.name,
        plannedSetId: plannedSetId,
        setKind: kind,
        reps: repetitions,
        weightKg: weightKg,
        durationSec: durationSec,
        distanceM: distanceM,
        startedAtMs: startedAtMs,
        finishedAtMs: finishedAtMs,
      ),
    ),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<ReplacePlannedExerciseFailure, Workout>> replacePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
    required String exerciseId,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}',
    data: ReplacePlannedExerciseRequest(exerciseId),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => ReplacePlannedExerciseFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ReplacePlannedExerciseFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<ApiError, String>> addPlannedExercise({
    required String workoutId,
    required String exerciseId,
    String? notes,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises',
    data: PlannedExerciseRequest(exerciseId: exerciseId, notes: notes),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<RemovePlannedExerciseFailure, Unit>> removePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: (error) => RemovePlannedExerciseFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => switch (error.code) {
      'workout.not_found' ||
      'exercise.not_found' ||
      'workout.planned_exercise.not_found' => RemovePlannedExerciseFailure.notFound(mapApiError(error)),
      'workout.planned_exercise.has_performed_sets' => RemovePlannedExerciseFailure.hasPerformedSets(
        mapApiError(error),
      ),
      _ => RemovePlannedExerciseFailure.unknown(mapApiError(error)),
    },
  );

  @override
  Future<Either<ReorderWorkoutExercisesFailure, Workout>> reorderExercises({
    required String workoutId,
    required List<String> plannedExerciseIds,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-order',
    data: ReorderWorkoutExercisesRequest(plannedExerciseIds),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => ReorderWorkoutExercisesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ReorderWorkoutExercisesFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<ApiError, Workout>> createSuperset({
    required String workoutId,
    required List<String> plannedExerciseIds,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/supersets',
    data: SupersetRequest(plannedExerciseIds),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<ApiError, Workout>> updateSuperset({
    required String workoutId,
    required String supersetId,
    required List<String> plannedExerciseIds,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/supersets/${Uri.encodeComponent(supersetId)}',
    data: SupersetRequest(plannedExerciseIds),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<ApiError, Workout>> deleteSuperset({required String workoutId, required String supersetId}) =>
      _api.delete(
        services: ApiServices.workouts,
        method: '/${Uri.encodeComponent(workoutId)}/supersets/${Uri.encodeComponent(supersetId)}',
        mappingFunc: WorkoutJsonMapper.map,
        errorMappingFunc: (error) => mapApiError(error),
        httpErrorMappingFunc: (error) => mapApiError(error),
      );

  @override
  Future<Either<ApiError, String>> updateSet({
    required String workoutId,
    required String setId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
    int? startedAtMs,
    int? finishedAtMs,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/set-executions/${Uri.encodeComponent(setId)}',
    data: SetExecutionRequest(
      outcome: outcome.name,
      plannedSetId: plannedSetId,
      setKind: kind,
      reps: repetitions,
      weightKg: weightKg,
      durationSec: durationSec,
      distanceM: distanceM,
      startedAtMs: startedAtMs,
      finishedAtMs: finishedAtMs,
    ),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<DeleteWorkoutSetFailure, Unit>> deleteSet({
    required String workoutId,
    required String setId,
  }) async {
    final result = await _api.delete<ApiError, Unit>(
      services: ApiServices.workouts,
      method: '/${Uri.encodeComponent(workoutId)}/set-executions/${Uri.encodeComponent(setId)}',
      mappingFunc: (_) => unit,
      errorMappingFunc: mapApiError,
      httpErrorMappingFunc: mapApiError,
    );
    return result.fold(
      (error) => switch ((error.statusCode, error.code)) {
        (404, 'workout.set_execution.not_found') => right(unit),
        (404, 'workout.not_found') => left(DeleteWorkoutSetFailure.workoutMissing(error)),
        (409, 'workout.not_running') => left(DeleteWorkoutSetFailure.notRunning(error)),
        _ => left(DeleteWorkoutSetFailure.unknown(error)),
      },
      right,
    );
  }

  @override
  Future<Either<ApiError, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/finish',
    data: FinishWorkoutRequest(
      confirmSkips: true,
      skipPlannedExerciseIds: skippedPlannedExerciseIds,
      skipPlannedSetIds: skippedPlannedSetIds,
    ),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => mapApiError(error),
    httpErrorMappingFunc: (error) => mapApiError(error),
  );

  @override
  Future<Either<UpdateWorkoutMetadataFailure, Workout>> updateMetadata({
    required String workoutId,
    required String title,
    required DateTime scheduledDate,
    String? notes,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}',
    data: UpdateWorkoutRequest(
      title: title,
      scheduledDate: WorkoutJsonMapper.dateToJson(scheduledDate),
      notes: notes,
    ),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => UpdateWorkoutMetadataFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => UpdateWorkoutMetadataFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<DeleteWorkoutFailure, Unit>> delete({
    required String workoutId,
  }) async {
    final result = await _api.delete<ApiError, Unit>(
      services: ApiServices.workouts,
      method: '/${Uri.encodeComponent(workoutId)}',
      mappingFunc: (_) => unit,
      errorMappingFunc: mapApiError,
      httpErrorMappingFunc: mapApiError,
    );
    return result.fold(
      (error) => error.statusCode == 404 && error.code == 'workout.not_found'
          ? right(unit)
          : left(DeleteWorkoutFailure.unknown(error)),
      right,
    );
  }

  @override
  Future<Either<ReplaceWorkoutPlanFailure, Workout>> replacePlan({
    required String workoutId,
    required List<PlannedExerciseInput> exercises,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/plan',
    data: ReplaceWorkoutPlanRequest(
      exercises: exercises.map(PlannedExerciseRequestMapper.map).toList(growable: false),
    ),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => ReplaceWorkoutPlanFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ReplaceWorkoutPlanFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<CorrectWorkoutFinishTimeFailure, Workout>> correctFinishTime({
    required String workoutId,
    required DateTime finishedAt,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/finish-time',
    data: CorrectWorkoutFinishTimeRequest(finishedAtMs: finishedAt.millisecondsSinceEpoch),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => CorrectWorkoutFinishTimeFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => CorrectWorkoutFinishTimeFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<UpdateWorkoutExecutionNotesFailure, String>> updateExecutionNotes({
    required String workoutId,
    required String executionId,
    required String? notes,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions/${Uri.encodeComponent(executionId)}/notes',
    data: UpdateExecutionNotesRequest(notes: notes),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => UpdateWorkoutExecutionNotesFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => UpdateWorkoutExecutionNotesFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<SkipWorkoutExerciseFailure, String>> skipExercise({
    required String workoutId,
    required String plannedExerciseId,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}/skip',
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => SkipWorkoutExerciseFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => SkipWorkoutExerciseFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<CorrectSkippedWorkoutExerciseFailure, Workout>> correctSkippedExercise({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    required List<SetExecutionInput> sets,
    String? notes,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions/${Uri.encodeComponent(executionId)}/correct-skip',
    data: CorrectSkippedExerciseRequest(
      actualExerciseId: actualExerciseId,
      sets: sets.map(SetExecutionRequestMapper.map).toList(growable: false),
      notes: notes,
    ),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => CorrectSkippedWorkoutExerciseFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => CorrectSkippedWorkoutExerciseFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<CancelWorkoutExerciseSelectionFailure, Unit>> cancelExerciseSelection({
    required String workoutId,
    required String executionId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions/${Uri.encodeComponent(executionId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: (error) => CancelWorkoutExerciseSelectionFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => CancelWorkoutExerciseSelectionFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<ChangeSelectedWorkoutExerciseFailure, String>> changeSelectedExercise({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    String? notes,
  }) => _api.patch(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions/${Uri.encodeComponent(executionId)}',
    data: ChangeSelectedExerciseRequest(
      actualExerciseId: actualExerciseId,
      notes: notes,
    ),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => ChangeSelectedWorkoutExerciseFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ChangeSelectedWorkoutExerciseFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<GetWorkoutCompletionPreviewFailure, CompletionPreview>> completionPreview({
    required String workoutId,
  }) => _api.get(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/completion-preview',
    mappingFunc: CompletionPreviewJsonMapper.map,
    errorMappingFunc: (error) => GetWorkoutCompletionPreviewFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => GetWorkoutCompletionPreviewFailure.unknown(mapApiError(error)),
  );
}
