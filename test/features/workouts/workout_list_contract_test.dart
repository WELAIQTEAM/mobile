import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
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
    await repo.list(programId: 'p', status: ['scheduled', 'in_progress']);
    await repo.list(sort: WorkoutListSort.scheduledDescending, offset: 50);
    await repo.list(scheduledFrom: DateTime(2026, 12, 1));
    await repo.list(scheduledTo: DateTime(2026, 12, 31));
    expect(requests[2].queryParameters, {'scheduled_from': '2026-12-01', 'limit': '50', 'offset': '0'});
    expect(requests[3].queryParameters, {'scheduled_to': '2026-12-31', 'limit': '50', 'offset': '0'});
    expect(requests.first.path, '/api/v1/workouts');
    expect(requests.first.queryParametersAll, {
      'program_id': ['p'],
      'status': ['scheduled', 'in_progress'],
      'limit': ['50'],
      'offset': ['0'],
    });
    expect(requests[1].queryParameters, {'sort': 'scheduledAt:desc', 'limit': '50', 'offset': '50'});
  });

  test('Only workout.sort.invalid maps to the sort failure', () {
    for (final code in ['workout.sort.invalid', 'another.error', '', null]) {
      final error = ApiError(type: ApiErrorType.response, statusCode: 422, code: code);
      final failure = ListWorkoutsFailure.fromApiError(error);
      expect(failure.error, same(error));
      expect(
        failure.type,
        code == 'workout.sort.invalid' ? ListWorkoutsFailureType.invalidSort : ListWorkoutsFailureType.unknown,
      );
    }
  });
}
