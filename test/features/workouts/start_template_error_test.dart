import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/presentation/start_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<StartWorkoutFailure> runRequest(Interceptor interceptor) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final service = DioService(client: dio, interceptors: [interceptor]);
    final result = await DioWorkoutRepository(service).start(WorkoutStartRequest('key', {'template_id': 'program-id'}));
    return result.fold((failure) => failure, (_) => throw StateError('Expected failure'));
  }

  test('preserves API fields while displaying a localized message', () async {
    final failure = await runRequest(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          handler.reject(
            DioException(
              requestOptions: request,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: request,
                statusCode: 409,
                data: {
                  'code': 'workout.already_in_progress',
                  'detail': 'server detail',
                  'meta': {'workoutId': 'abc'},
                },
              ),
            ),
          );
        },
      ),
    );
    expect(failure.type, StartWorkoutFailureType.unknown);
    expect(failure.error.type, ApiErrorType.response);
    expect(failure.error.code, 'workout.already_in_progress');
    expect(failure.error.statusCode, 409);
    expect(failure.error.meta['workoutId'], 'abc');
    expect(failure.error.detail, 'server detail');
    expect(failure.displayableError().message, 'Действие недоступно в текущем состоянии тренировки.');
  });

  test('preserves cancellation as a distinct API error', () async {
    final failure = await runRequest(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          handler.reject(DioException(requestOptions: request, type: DioExceptionType.cancel));
        },
      ),
    );
    expect(failure.type, StartWorkoutFailureType.unknown);
    expect(failure.error.type, ApiErrorType.cancelled);
  });
}
