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

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/completion_preview.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/data/mappers/completion_preview_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_id_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_summary_json_mapper.dart';

class DioWorkoutRepository implements WorkoutRepository {
  const DioWorkoutRepository(this._api);

  final DioService _api;

  @override
  Future<Either<WorkoutFailure, List<WorkoutSummary>>> list({
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  }) => _api.get(
    services: ApiServices.workouts,
    method: '',
    query: ListWorkoutsQuery(
      status: status,
      scheduledFrom: scheduledFrom,
      scheduledTo: scheduledTo,
      limit: limit,
      offset: offset,
    ),
    mappingFunc: WorkoutSummaryJsonMapper.mapList,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.listWorkouts, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.listWorkouts, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> getById(
    String id,
  ) => _api.get(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.loadWorkout, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.loadWorkout, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> create({
    required String title,
    DateTime? scheduledDate,
    bool startNow = false,
    List<PlannedExerciseInput>? exercises,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '',
    data: CreateWorkoutRequest(
      title: title,
      scheduledDate: scheduledDate == null ? null : WorkoutJsonMapper.dateToJson(scheduledDate),
      startNow: startNow,
      exercises: exercises?.map(PlannedExerciseRequestMapper.map).toList(growable: false),
    ),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.createWorkout, mapApiError(error)),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.createWorkout, mapApiError(error)),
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
    errorMappingFunc: UpdateRestSecondsFailure.unknown,
    httpErrorMappingFunc: UpdateRestSecondsFailure.unknown,
  );

  @override
  Future<Either<WorkoutFailure, Workout>> start(String id) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(id)}/start',
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.startWorkout, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.startWorkout, error),
  );

  @override
  Future<Either<WorkoutFailure, String>> selectExercise({
    required String workoutId,
    String? plannedExerciseId,
    required String actualExerciseId,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions',
    data: SelectWorkoutExerciseRequest(
      plannedExerciseId: plannedExerciseId,
      actualExerciseId: actualExerciseId,
    ),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.selectExercise, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.selectExercise, error),
  );

  @override
  Future<Either<WorkoutFailure, String>> recordSet({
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
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.recordSet, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.recordSet, error),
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
    errorMappingFunc: ReplacePlannedExerciseFailure.unknown,
    httpErrorMappingFunc: ReplacePlannedExerciseFailure.unknown,
  );

  @override
  Future<Either<WorkoutFailure, String>> addPlannedExercise({
    required String workoutId,
    required String exerciseId,
    String? notes,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises',
    data: PlannedExerciseRequest(exerciseId: exerciseId, notes: notes),
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.addExercise, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.addExercise, error),
  );

  @override
  Future<Either<RemovePlannedExerciseFailure, Unit>> removePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: RemovePlannedExerciseFailure.unknown,
    httpErrorMappingFunc: (error) => switch (error.code) {
      'workout.not_found' || 'exercise.not_found' => RemovePlannedExerciseFailure.notFound(error),
      'workout.planned_exercise.has_performed_sets' => RemovePlannedExerciseFailure.hasPerformedSets(error),
      _ => RemovePlannedExerciseFailure.unknown(error),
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
    errorMappingFunc: ReorderWorkoutExercisesFailure.unknown,
    httpErrorMappingFunc: ReorderWorkoutExercisesFailure.unknown,
  );

  @override
  Future<Either<WorkoutFailure, Workout>> createSuperset({
    required String workoutId,
    required List<String> plannedExerciseIds,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/supersets',
    data: SupersetRequest(plannedExerciseIds),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.superset, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.superset, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> updateSuperset({
    required String workoutId,
    required String supersetId,
    required List<String> plannedExerciseIds,
  }) => _api.put(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/supersets/${Uri.encodeComponent(supersetId)}',
    data: SupersetRequest(plannedExerciseIds),
    mappingFunc: WorkoutJsonMapper.map,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.superset, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.superset, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> deleteSuperset({required String workoutId, required String supersetId}) =>
      _api.delete(
        services: ApiServices.workouts,
        method: '/${Uri.encodeComponent(workoutId)}/supersets/${Uri.encodeComponent(supersetId)}',
        mappingFunc: WorkoutJsonMapper.map,
        errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.superset, error),
        httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.superset, error),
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
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.updateSet, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.updateSet, error),
  );

  @override
  Future<Either<WorkoutFailure, Unit>> deleteSet({
    required String workoutId,
    required String setId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/set-executions/${Uri.encodeComponent(setId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.deleteSet, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.deleteSet, error),
  );

  @override
  Future<Either<WorkoutFailure, Workout>> finish({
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
    errorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.finishWorkout, error),
    httpErrorMappingFunc: (error) => WorkoutFailure(WorkoutFailureType.finishWorkout, error),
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
    errorMappingFunc: UpdateWorkoutMetadataFailure.unknown,
    httpErrorMappingFunc: UpdateWorkoutMetadataFailure.unknown,
  );

  @override
  Future<Either<DeleteWorkoutFailure, Unit>> delete({
    required String workoutId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: DeleteWorkoutFailure.unknown,
    httpErrorMappingFunc: DeleteWorkoutFailure.unknown,
  );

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
    errorMappingFunc: ReplaceWorkoutPlanFailure.unknown,
    httpErrorMappingFunc: ReplaceWorkoutPlanFailure.unknown,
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
    errorMappingFunc: CorrectWorkoutFinishTimeFailure.unknown,
    httpErrorMappingFunc: CorrectWorkoutFinishTimeFailure.unknown,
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
    errorMappingFunc: UpdateWorkoutExecutionNotesFailure.unknown,
    httpErrorMappingFunc: UpdateWorkoutExecutionNotesFailure.unknown,
  );

  @override
  Future<Either<SkipWorkoutExerciseFailure, String>> skipExercise({
    required String workoutId,
    required String plannedExerciseId,
  }) => _api.post(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/planned-exercises/${Uri.encodeComponent(plannedExerciseId)}/skip',
    mappingFunc: WorkoutIdJsonMapper.map,
    errorMappingFunc: SkipWorkoutExerciseFailure.unknown,
    httpErrorMappingFunc: SkipWorkoutExerciseFailure.unknown,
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
    errorMappingFunc: CorrectSkippedWorkoutExerciseFailure.unknown,
    httpErrorMappingFunc: CorrectSkippedWorkoutExerciseFailure.unknown,
  );

  @override
  Future<Either<CancelWorkoutExerciseSelectionFailure, Unit>> cancelExerciseSelection({
    required String workoutId,
    required String executionId,
  }) => _api.delete(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/exercise-executions/${Uri.encodeComponent(executionId)}',
    mappingFunc: (_) => unit,
    errorMappingFunc: CancelWorkoutExerciseSelectionFailure.unknown,
    httpErrorMappingFunc: CancelWorkoutExerciseSelectionFailure.unknown,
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
    errorMappingFunc: ChangeSelectedWorkoutExerciseFailure.unknown,
    httpErrorMappingFunc: ChangeSelectedWorkoutExerciseFailure.unknown,
  );

  @override
  Future<Either<GetWorkoutCompletionPreviewFailure, CompletionPreview>> completionPreview({
    required String workoutId,
  }) => _api.get(
    services: ApiServices.workouts,
    method: '/${Uri.encodeComponent(workoutId)}/completion-preview',
    mappingFunc: CompletionPreviewJsonMapper.map,
    errorMappingFunc: GetWorkoutCompletionPreviewFailure.unknown,
    httpErrorMappingFunc: GetWorkoutCompletionPreviewFailure.unknown,
  );
}
