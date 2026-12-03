import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';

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

  static TrainingProgram _program(Object? value) {
    final json = jsonObject(value);
    final counts = jsonObject(json['counts']);
    final closed = json['closed_at_ms'] as int?;
    return TrainingProgram(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      status: requiredString(json, 'status'),
      startDate: DateTime.parse(requiredString(json, 'start_date')),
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
