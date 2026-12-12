import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Program and general list serialize the all-time workout query', () async {
    final requests = <Uri>[];
    final repo = DioWorkoutRepository(
      DioService(
        client: Dio(BaseOptions(baseUrl: 'https://example.test')),
        interceptors: [
          InterceptorsWrapper(
            onRequest: (request, handler) {
              requests.add(request.uri);
              handler.resolve(Response<dynamic>(requestOptions: request, statusCode: 200, data: []));
            },
          ),
        ],
      ),
    );
    await repo.list(programId: 'p', status: ['finished', 'in_progress']);
    await repo.list(sort: WorkoutListSort.startedDescending, offset: 50);
    expect(requests.first.path, '/api/v1/workouts');
    expect(requests.first.queryParametersAll, {
      'program_id': ['p'],
      'status': ['finished', 'in_progress'],
      'limit': ['50'],
      'offset': ['0'],
    });
    expect(requests[1].queryParameters, {'sort': 'startedAt:desc', 'limit': '50', 'offset': '50'});
  });
}
