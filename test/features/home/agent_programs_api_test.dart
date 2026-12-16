import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/features/home/domain/model/failures/get_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const row = {
    'id': 'p',
    'title': 'Program',
    'status': 'draft',
    'duration_weeks': 4,
    'phases': [],
    'counts': {'total': 0, 'finished': 0},
  };
  late Object body;
  late RequestOptions request;
  var status = 200;
  final api = ProgramsApi(
    DioService(
      client: Dio(BaseOptions(baseUrl: 'https://example.test')),
      interceptors: [
        InterceptorsWrapper(
          onRequest: (r, h) {
            request = r;
            final response = Response<dynamic>(requestOptions: r, statusCode: status, data: body);
            if (status == 200) {
              h.resolve(response);
            } else {
              h.reject(DioException.badResponse(statusCode: status, requestOptions: r, response: response));
            }
          },
        ),
      ],
    ),
  );
  test('old unfiltered response excludes unknown or foreign authors and closed programs', () async {
    body = [
      row,
      {...row, 'created_by': 'other'},
      {...row, 'created_by': 'chatgpt', 'original_prompt_preview': 'preview'},
      {...row, 'created_by': 'chatgpt', 'status': 'active', 'start_date': '2020-01-01'},
      {...row, 'created_by': 'chatgpt', 'status': 'finished'},
    ];
    final result = (await api.byAuthor('chatgpt')).getSuccess()!;
    expect(request.queryParameters, {'created_by': 'chatgpt'});
    expect(result.map((p) => p.status), ['active', 'draft']);
    expect(result.last.originalPromptPreview, 'preview');
    expect(result.first.changes, isEmpty);
    expect((await api.list()).getSuccess()!.first.createdBy, isNull);
  });
  test('details retain server order, ignore malformed optional values', () async {
    body = {
      ...row,
      'created_by': 'claude',
      'created_at': '2026-10-12T11:15:00Z',
      'average_planned_duration_minutes': 50,
      'original_prompt': 'initial',
      'changes': [
        {'created_at': '2026-11-02T11:15:00Z', 'provider': 'claude', 'prompt': 'new', 'summary': 'done'},
        {'prompt': 'old'},
        false,
        {},
      ],
    };
    final p = (await api.get('p')).getSuccess()!;
    expect(p.createdAt, DateTime.utc(2026, 10, 12, 11, 15));
    expect(p.originalPrompt, 'initial');
    expect(p.averagePlannedDurationMinutes, 50);
    expect(p.changes.map((c) => c.prompt), ['new', 'old']);
    expect(p.changes.first.summary, 'done');
    body = {...row, 'average_planned_duration_minutes': '50', 'original_prompt': ' ', 'changes': false};
    final partial = (await api.get('p')).getSuccess()!;
    expect(partial.averagePlannedDurationMinutes, isNull);
    expect(partial.originalPrompt, isNull);
    expect(partial.changes, isEmpty);
  });
  test('typed authorization, missing program and unknown errors', () async {
    status = 401;
    body = {'code': 'unauthenticated'};
    expect((await api.byAuthor('claude')).getFailure()!.type, ListProgramsFailureType.unauthenticated);
    expect((await api.get('p')).getFailure()!.type, GetProgramFailureType.unauthenticated);
    status = 404;
    body = {'code': 'program.not_found'};
    expect((await api.get('p')).getFailure()!.type, GetProgramFailureType.missing);
    body = {'code': 'unexpected'};
    expect((await api.get('p')).getFailure()!.type, GetProgramFailureType.unknown);
    status = 200;
  });
}
