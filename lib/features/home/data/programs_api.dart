import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/failures/set_program_schedule_failure.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/workouts/data/mappers/workout_template_mapper.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_template_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/save_workout_template_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';

class ProgramsApi {
  const ProgramsApi(this._api);
  final DioService _api;

  Future<Either<ApiError, List<TrainingProgram>>> list({String? status}) => _api.get(
    services: ApiServices.programs,
    method: '',
    query: status == null ? null : _Fields({'status': status}),
    mappingFunc: (value) => List.unmodifiable(jsonArray(value).map(_program)),
    errorMappingFunc: mapApiError,
    httpErrorMappingFunc: mapApiError,
  );

  Future<Either<ApiError, TrainingProgram>> get(String id) => _api.get(
    services: ApiServices.programs,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: _program,
    errorMappingFunc: mapApiError,
    httpErrorMappingFunc: mapApiError,
  );

  Future<Either<ApiError, TrainingProgram>> create({
    required String title,
    required DateTime startDate,
    required int durationWeeks,
    List<ProgramPhase>? phases,
  }) => _command(
    '',
    data: _Fields({
      'title': title,
      'start_date': startDate.toIso8601String().split('T').first,
      'duration_weeks': durationWeeks,
      if (phases != null)
        'phases': [
          for (final phase in phases) {'title': phase.title, 'duration_weeks': phase.durationWeeks},
        ],
    }),
  );

  Future<Either<ApiError, TrainingProgram>> activate(String id) => _command('/${Uri.encodeComponent(id)}/activate');
  Future<Either<ApiError, TrainingProgram>> endEarly(String id) => _command('/${Uri.encodeComponent(id)}/end-early');
  Future<Either<ApiError, TrainingProgram>> _command(String path, {Jsonable? data}) => _api.post(
    services: ApiServices.programs,
    method: path,
    data: data,
    mappingFunc: _program,
    errorMappingFunc: mapApiError,
    httpErrorMappingFunc: mapApiError,
  );

  Future<Either<ApiError, ({String oldProgramId, String newProgramId})>> replace(
    String id, {
    required String replacementProgramId,
    required String idempotencyKey,
  }) => _api.post(
    services: ApiServices.programs,
    method: '/${Uri.encodeComponent(id)}/replace',
    data: _Fields({'replacement_program_id': replacementProgramId}),
    options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    mappingFunc: (value) {
      final json = jsonObject(value);
      return (
        oldProgramId: requiredString(json, 'old_program_id'),
        newProgramId: requiredString(json, 'new_program_id'),
      );
    },
    errorMappingFunc: mapApiError,
    httpErrorMappingFunc: mapApiError,
  );

  String _templates(String programId) => '/${Uri.encodeComponent(programId)}/workout-templates';

  Future<Either<LoadHomeFailure, TemplatePreview>> preview(String programId, DateTime date) => _api.get(
    services: ApiServices.programs,
    method: _templates(programId),
    query: _Fields({'date': date.toIso8601String().split('T').first}),
    mappingFunc: (value) {
      final json = jsonObject(value);
      return (
        date: DateTime.parse(requiredString(json, 'date')),
        recommendedId: json['recommended_template_id'] as String?,
        templates: List<WorkoutTemplate>.unmodifiable(jsonArray(json['templates']).map(workoutTemplateFromJson)),
      );
    },
    errorMappingFunc: _previewFailure,
    httpErrorMappingFunc: _previewFailure,
  );

  Future<Either<LoadWorkoutTemplateFailure, WorkoutTemplate>> template(String programId, String templateId) => _api.get(
    services: ApiServices.programs,
    method: '${_templates(programId)}/${Uri.encodeComponent(templateId)}',
    mappingFunc: workoutTemplateFromJson,
    errorMappingFunc: (cause) => LoadWorkoutTemplateFailure.unknown(mapApiError(cause)),
    httpErrorMappingFunc: (cause) => LoadWorkoutTemplateFailure.unknown(mapApiError(cause)),
  );

  Future<Either<SaveWorkoutTemplateFailure, WorkoutTemplate>> saveTemplate(
    String programId, {
    String? templateId,
    required String title,
    required List<PlannedExercise> exercises,
  }) {
    final body = _Fields({'title': title, 'exercises': exercises.map(templateExerciseToJson).toList()});
    if (templateId == null) {
      return _api.post(
        services: ApiServices.programs,
        method: _templates(programId),
        data: body,
        mappingFunc: workoutTemplateFromJson,
        errorMappingFunc: (cause) => SaveWorkoutTemplateFailure.unknown(mapApiError(cause)),
        httpErrorMappingFunc: (cause) => SaveWorkoutTemplateFailure.unknown(mapApiError(cause)),
      );
    }
    return _api.put(
      services: ApiServices.programs,
      method: '${_templates(programId)}/${Uri.encodeComponent(templateId)}',
      data: body,
      mappingFunc: workoutTemplateFromJson,
      errorMappingFunc: (cause) => SaveWorkoutTemplateFailure.unknown(mapApiError(cause)),
      httpErrorMappingFunc: (cause) => SaveWorkoutTemplateFailure.unknown(mapApiError(cause)),
    );
  }

  Future<Either<SetProgramScheduleFailure, ProgramSchedule>> setSchedule(
    String programId,
    List<int> weekdays,
    List<String> templateIds,
  ) => _api.put(
    services: ApiServices.programs,
    method: '/${Uri.encodeComponent(programId)}/schedule',
    data: _Fields({'weekdays': weekdays, 'template_ids': templateIds}),
    mappingFunc: _schedule,
    errorMappingFunc: _scheduleFailure,
    httpErrorMappingFunc: _scheduleFailure,
  );

  static LoadHomeFailure _previewFailure(Object? cause) {
    final error = mapApiError(cause);
    return switch ((error.statusCode, error.code)) {
      (404, 'program.not_found') => LoadHomeFailure.programMissing(error),
      _ => LoadHomeFailure.unknown(error),
    };
  }

  static SetProgramScheduleFailure _scheduleFailure(Object? cause) {
    final error = mapApiError(cause);
    return switch ((error.statusCode, error.code)) {
      (404, 'program.not_found') => SetProgramScheduleFailure.programMissing(error),
      (409, 'program.state.conflict') => SetProgramScheduleFailure.programClosed(error),
      (422, 'program.schedule.invalid') => SetProgramScheduleFailure.invalidSchedule(error),
      _ => SetProgramScheduleFailure.unknown(error),
    };
  }

  static ProgramSchedule _schedule(Object? data) {
    final json = jsonObject(data ?? const <String, dynamic>{});
    return (
      weekdays: List<int>.unmodifiable(json['weekdays'] ?? const []),
      templateIds: List<String>.unmodifiable(json['template_ids'] ?? const []),
    );
  }

  static TrainingProgram _program(Object? value) {
    final json = jsonObject(value);
    final counts = jsonObject(json['counts']);
    final schedule = _schedule(json['schedule']);
    final closed = json['closed_at_ms'] as int?;
    final start = json['start_date'] as String?;
    return TrainingProgram(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      status: requiredString(json, 'status'),
      startDate: start == null ? null : DateTime.parse(start),
      durationWeeks: requiredInt(json, 'duration_weeks'),
      phases: List.unmodifiable(
        jsonArray(json['phases']).map((value) {
          final phase = jsonObject(value);
          return (title: requiredString(phase, 'title'), durationWeeks: requiredInt(phase, 'duration_weeks'));
        }),
      ),
      counts: (
        total: requiredInt(counts, 'total'),
        finished: requiredInt(counts, 'finished'),
        skipped: requiredInt(counts, 'skipped'),
      ),
      weekdays: schedule.weekdays,
      templateIds: schedule.templateIds,
      currentWeek: json['current_week'] as int?,
      currentPhase: json['current_phase'] as int?,
      closureReason: json['closure_reason'] as String?,
      replacedByProgramId: json['replaced_by_program_id'] as String?,
      closedAt: closed == null ? null : DateTime.fromMillisecondsSinceEpoch(closed, isUtc: true),
    );
  }
}

class _Fields implements Jsonable {
  const _Fields(this.value);
  final Map<String, dynamic> value;
  @override
  Map<String, dynamic> toJson() => value;
}
