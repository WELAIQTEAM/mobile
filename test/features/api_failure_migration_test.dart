import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/catalog/data/dio_catalog_repository.dart';
import 'package:fitai/features/journal/data/dio_workout_history_repository.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/profile/data/dio_profile_repository.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';
import 'package:fitai/features/progress/data/dio_progress_repository.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/domain/model/failures/remove_planned_exercise_failure.dart';
import 'package:flutter_test/flutter_test.dart';

DioService api({String? code, int status = 409, DioExceptionType type = DioExceptionType.badResponse}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  return DioService(
    client: dio,
    interceptors: [
      InterceptorsWrapper(
        onRequest: (request, handler) {
          handler.reject(
            DioException(
              requestOptions: request,
              type: type,
              response: type == DioExceptionType.badResponse
                  ? Response<dynamic>(
                      requestOptions: request,
                      statusCode: status,
                      data: {
                        'code': code,
                        'detail': 'server detail',
                        'meta': {'workoutId': '123'},
                      },
                    )
                  : null,
            ),
          );
        },
      ),
    ],
  );
}

void main() {
  test('profile not found remains a distinct startup outcome', () async {
    final known = (await DioProfileRepository(
      api(code: 'profile.not_found', status: 404),
    ).getProfile()).fold((e) => e, (_) => throw StateError('expected failure'));
    final other = (await DioProfileRepository(
      api(code: 'http.not_found', status: 404),
    ).getProfile()).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(known.type, ProfileFailureType.notFound);
    expect(other.type, ProfileFailureType.load);
    expect(known.cause.code, 'profile.not_found');
  });

  test('catalog and progress retain response and cancellation', () async {
    final catalog = (await DioCatalogRepository(
      api(code: 'catalog.request.invalid', status: 422),
    ).muscles()).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(catalog.error.code, 'catalog.request.invalid');
    expect(catalog.error.meta['workoutId'], '123');
    final progress = (await DioProgressRepository(
      api(type: DioExceptionType.cancel),
    ).summary(ProgressPeriod.week)).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(progress.error.type, ApiErrorType.cancelled);
  });

  test('history keeps typed invalid query and its error', () async {
    final failure = (await DioWorkoutHistoryRepository(
      api(status: 422, code: 'workout.request.invalid'),
    ).list(startedFromMs: 0, startedToMs: 1)).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(failure.type, LoadWorkoutHistoryFailureType.invalidQuery);
    expect(failure.error.code, 'workout.request.invalid');
  });

  test('workout conflicts remain distinct and retain metadata', () async {
    Future<RemovePlannedExerciseFailure> remove(String code) async =>
        (await DioWorkoutRepository(api(code: code)).removePlannedExercise(
          workoutId: 'w',
          plannedExerciseId: 'e',
        )).fold((e) => e, (_) => throw StateError('expected failure'));
    final known = await remove('workout.planned_exercise.has_performed_sets');
    final other = await remove('workout.plan.frozen');
    expect(known.type, RemovePlannedExerciseFailureType.hasPerformedSets);
    expect(other.type, RemovePlannedExerciseFailureType.unknown);
    expect(known.error.meta['workoutId'], '123');
  });
}
