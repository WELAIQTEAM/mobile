import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/domain/model/failures/create_workout_failure.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/presentation/create_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<CreateWorkoutFailure> runRequest(Interceptor interceptor) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final service = DioService(client: dio, interceptors: [interceptor]);
    final result = await CreateWorkoutUseCase(DioWorkoutRepository(service)).execute('program-id');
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
    expect(failure.type, CreateWorkoutFailureType.unknown);
    expect(failure.error.type, ApiErrorType.response);
    expect(failure.error.code, 'workout.already_in_progress');
    expect(failure.error.statusCode, 409);
    expect(failure.error.meta['workoutId'], 'abc');
    expect(failure.error.detail, 'server detail');
    expect(failure.displayableError().message, 'Не удалось создать тренировку.');
  });

  test('preserves cancellation as a distinct API error', () async {
    final failure = await runRequest(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          handler.reject(DioException(requestOptions: request, type: DioExceptionType.cancel));
        },
      ),
    );
    expect(failure.type, CreateWorkoutFailureType.unknown);
    expect(failure.error.type, ApiErrorType.cancelled);
  });
}
