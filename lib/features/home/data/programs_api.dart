import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/features/home/domain/model/failures/activate_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/create_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/get_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/failures/replace_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/set_program_schedule_failure.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/workouts/data/mappers/workout_template_mapper.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_template_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/save_workout_template_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';

class ProgramsApi implements ProgramRepository {
  const ProgramsApi(this._api);
  final DioService _api;

  @override
  Future<Either<ListProgramsFailure, List<TrainingProgram>>> list({String? status}) => _list(status: status);
  @override
  Future<Either<ListProgramsFailure, List<TrainingProgram>>> byAuthor(String provider) => _list(provider: provider);

  Future<Either<ListProgramsFailure, List<TrainingProgram>>> _list({String? status, String? provider}) => _api.get(
    services: ApiServices.programs,
    method: '',
    query: status == null && provider == null ? null : _Fields({'status': ?status, 'created_by': ?provider}),
    mappingFunc: (value) {
      final rows = jsonArray(value).map(jsonObject);
      if (provider == null) return List<TrainingProgram>.unmodifiable(rows.map(_program));
      // Older servers may ignore the author filter.
      final programs = rows.where((row) => row['created_by'] == provider).map(_program).toList();
      return List<TrainingProgram>.unmodifiable([
        for (final status in ['active', 'draft']) ...programs.where((p) => p.status == status),
      ]);
    },
    errorMappingFunc: (error) => ListProgramsFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (response) {
      final error = mapApiError(response);
      return error.statusCode == 401 ? ListProgramsFailure.unauthenticated(error) : ListProgramsFailure.unknown(error);
    },
  );

  @override
  Future<Either<GetProgramFailure, TrainingProgram>> get(String id) => _api.get(
    services: ApiServices.programs,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: _program,
    errorMappingFunc: (error) => GetProgramFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (response) {
      final error = mapApiError(response);
      return switch ((error.statusCode, error.code)) {
        (401, _) => GetProgramFailure.unauthenticated(error),
        (404, 'program.not_found') => GetProgramFailure.missing(error),
        _ => GetProgramFailure.unknown(error),
      };
    },
  );

  @override
  Future<Either<CreateProgramFailure, TrainingProgram>> create({
    required String title,
    required int durationWeeks,
    List<ProgramPhase>? phases,
  }) => _api.post(
    services: ApiServices.programs,
    method: '',
    data: _Fields({
      'title': title,
      'duration_weeks': durationWeeks,
      if (phases != null)
        'phases': [
          for (final phase in phases) {'title': phase.title, 'duration_weeks': phase.durationWeeks},
        ],
    }),
    mappingFunc: _program,
    errorMappingFunc: (error) => CreateProgramFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => CreateProgramFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<ActivateProgramFailure, TrainingProgram>> activate(String id) => _api.post(
    services: ApiServices.programs,
    method: '/${Uri.encodeComponent(id)}/activate',
    mappingFunc: _program,
    errorMappingFunc: (error) => ActivateProgramFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ActivateProgramFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<ReplaceProgramFailure, ({String oldProgramId, String newProgramId})>> replace(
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
    errorMappingFunc: (error) => ReplaceProgramFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => ReplaceProgramFailure.unknown(mapApiError(error)),
  );

  String _templates(String programId) => '/${Uri.encodeComponent(programId)}/workout-templates';

  @override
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

  @override
  Future<Either<LoadWorkoutTemplateFailure, WorkoutTemplate>> template(String programId, String templateId) => _api.get(
    services: ApiServices.programs,
    method: '${_templates(programId)}/${Uri.encodeComponent(templateId)}',
    mappingFunc: workoutTemplateFromJson,
    errorMappingFunc: (cause) => LoadWorkoutTemplateFailure.unknown(mapApiError(cause)),
    httpErrorMappingFunc: (cause) => LoadWorkoutTemplateFailure.unknown(mapApiError(cause)),
  );

  @override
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

  @override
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

  static String? _text(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;
  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value)?.toUtc() : null;
  static TrainingProgram _program(Object? value) {
    final json = jsonObject(value);
    final counts = jsonObject(json['counts']);
    final schedule = _schedule(json['schedule']);
    final start = json['start_date'] as String?;
    return TrainingProgram(
      id: requiredString(json, 'id'),
      createdBy: _text(json['created_by']),
      createdAt: _date(json['created_at']),
      originalPrompt: _text(json['original_prompt']),
      originalPromptPreview: _text(json['original_prompt_preview']),
      averagePlannedDurationMinutes: switch (json['average_planned_duration_minutes']) {
        final int n when n > 0 => n,
        _ => null,
      },
      changes: List.unmodifiable([
        if (json['changes'] case final List changes)
          for (final change in changes.whereType<Map>())
            if (_text(change['prompt']) != null || _text(change['summary']) != null)
              (
                createdAt: _date(change['created_at']),
                provider: _text(change['provider']),
                prompt: _text(change['prompt']),
                summary: _text(change['summary']),
              ),
      ]),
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
      ),
      weekdays: schedule.weekdays,
      templateIds: schedule.templateIds,
      currentWeek: json['current_week'] as int?,
      currentPhase: json['current_phase'] as int?,
    );
  }
}

class _Fields implements Jsonable {
  const _Fields(this.value);
  final Map<String, dynamic> value;
  @override
  Map<String, dynamic> toJson() => value;
}
