import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Program lifecycle uses the Swagger paths, bodies and replacement key', () async {
    final requests = <RequestOptions>[];
    const draft = {
      'id': 'p',
      'title': 'Strength',
      'status': 'draft',
      'start_date': null,
      'duration_weeks': 4,
      'phases': [
        {'title': 'Build', 'duration_weeks': 4},
      ],
      'counts': {'total': 3, 'finished': 0, 'skipped': 0},
    };
    final api = ProgramsApi(
      DioService(
        client: Dio(BaseOptions(baseUrl: 'https://example.test')),
        interceptors: [
          InterceptorsWrapper(
            onRequest: (request, handler) {
              requests.add(request);
              final response = request.path.endsWith('/replace')
                  ? {'old_program_id': 'p', 'new_program_id': 'draft'}
                  : request.method == 'GET' && request.path == '/api/v1/programs'
                  ? [draft]
                  : draft;
              handler.resolve(
                Response<dynamic>(
                  requestOptions: request,
                  statusCode: request.method == 'POST' && request.path == '/api/v1/programs' ? 201 : 200,
                  data: response,
                ),
              );
            },
          ),
        ],
      ),
    );
    final list = (await api.list(status: 'draft')).getSuccess()!;
    expect(list.single.startDate, isNull);
    expect(list.single.templateOn(DateTime(2026, 12, 7)), isNull);
    expect(list.single.currentPhase, isNull);
    expect(list.single.phases.single, (title: 'Build', durationWeeks: 4));
    expect(requests.last.queryParameters, {'status': 'draft'});
    await api.get('p');
    await api.create(title: 'Strength', startDate: DateTime(2026, 12, 7), durationWeeks: 4);
    expect(requests.last.data, {'title': 'Strength', 'start_date': '2026-12-07', 'duration_weeks': 4});
    await api.activate('p');
    await api.endEarly('p');
    final replacement = (await api.replace(
      'p',
      replacementProgramId: 'draft',
      idempotencyKey: 'operation',
    )).getSuccess()!;
    expect(replacement, (oldProgramId: 'p', newProgramId: 'draft'));
    expect(requests.last.headers['Idempotency-Key'], 'operation');
    expect(requests.last.data, {'replacement_program_id': 'draft'});
    expect(requests.map((r) => '${r.method} ${r.path}'), [
      'GET /api/v1/programs',
      'GET /api/v1/programs/p',
      'POST /api/v1/programs',
      'POST /api/v1/programs/p/activate',
      'POST /api/v1/programs/p/end-early',
      'POST /api/v1/programs/p/replace',
    ]);
  });
}
