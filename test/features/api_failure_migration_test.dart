import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/workouts/data/dio_exercise_repository.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/profile/domain/model/failures/get_profile_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/catalog/data/dio_catalog_repository.dart';
import 'package:fitai/features/journal/data/dio_workout_history_repository.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/profile/data/dio_profile_repository.dart';
import 'package:fitai/features/progress/data/dio_progress_repository.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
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
  test('profile lookup preserves notFound through the use case', () async {
    final repository = DioProfileRepository(api(code: 'profile.not_found', status: 404));
    final failure = (await GetProfileUseCase(repository).execute()).getFailure()!;
    expect(failure.type, GetProfileFailureType.notFound);
    expect(failure.error.statusCode, 404);
  });

  for (final cancelled in [false, true]) {
    test('operation failures preserve ${cancelled ? "cancellation" : "unknown response context"}', () async {
      final service = cancelled ? api(type: DioExceptionType.cancel) : api(code: 'new.error');
      final workouts = DioWorkoutRepository(service);
      final programs = ProgramsApi(service);
      final errors = [
        (await DioProfileRepository(service).saveProfile(gender: 'male', weightKg: 70)).getFailure()!.error,
        (await DioExerciseRepository(service).getById('e')).getFailure()!.error,
        (await workouts.getById('w')).getFailure()!.error,
        (await workouts.addPlannedExercise(workoutId: 'w', exerciseId: 'e')).getFailure()!.error,
        (await workouts.recordSet(
          workoutId: 'w',
          plannedExerciseId: 'e',
          outcome: WorkoutSetOutcome.performed,
          kind: 'normal',
          repetitions: 5,
        )).getFailure()!.error,
        (await workouts.updateSet(
          workoutId: 'w',
          setId: 's',
          outcome: WorkoutSetOutcome.performed,
          kind: 'normal',
          repetitions: 5,
        )).getFailure()!.error,
        (await workouts.finish(
          workoutId: 'w',
          skippedPlannedExerciseIds: [],
          skippedPlannedSetIds: [],
        )).getFailure()!.error,
        (await programs.list()).getFailure()!.error,
        (await programs.get('p')).getFailure()!.error,
        (await programs.create(title: 'Plan', durationWeeks: 4)).getFailure()!.error,
        (await programs.activate('p')).getFailure()!.error,
        (await programs.replace('p', replacementProgramId: 'r', idempotencyKey: 'key')).getFailure()!.error,
      ];
      for (final error in errors) {
        expect(error.type, cancelled ? ApiErrorType.cancelled : ApiErrorType.response);
        if (!cancelled) {
          expect(error.code, 'new.error');
          expect(error.statusCode, 409);
          expect(error.detail, 'server detail');
          expect(error.meta['workoutId'], '123');
        }
      }
    });
  }

  test('workout list maps only the invalid sort code and retains the API context', () async {
    for (final code in ['workout.sort.invalid', 'another.error', '', null]) {
      final result = await DioWorkoutRepository(api(code: code, status: 422)).list();
      final failure = result.fold((failure) => failure, (_) => throw StateError('expected failure'));
      expect(
        failure.type,
        code == 'workout.sort.invalid' ? ListWorkoutsFailureType.invalidSort : ListWorkoutsFailureType.unknown,
      );
      expect(failure.error.statusCode, 422);
      expect(failure.error.meta['workoutId'], '123');
    }
  });

  test('profile not found remains a distinct startup outcome', () async {
    final known = (await DioProfileRepository(
      api(code: 'profile.not_found', status: 404),
    ).getProfile()).fold((e) => e, (_) => throw StateError('expected failure'));
    final other = (await DioProfileRepository(
      api(code: 'http.not_found', status: 404),
    ).getProfile()).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(known.type, GetProfileFailureType.notFound);
    expect(other.type, GetProfileFailureType.unknown);
    expect(known.error.code, 'profile.not_found');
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

  for (final (status, code, expected) in [
    (404, 'workout.set_execution.not_found', null),
    (404, 'workout.not_found', DeleteWorkoutSetFailureType.workoutMissing),
    (409, 'workout.not_running', DeleteWorkoutSetFailureType.notRunning),
    (404, 'unknown', DeleteWorkoutSetFailureType.unknown),
    (409, 'workout.set_execution.not_found', DeleteWorkoutSetFailureType.unknown),
  ]) {
    test('Delete response $status $code maps to $expected', () async {
      final repo = DioWorkoutRepository(api(status: status, code: code));
      final result = await repo.deleteSet(workoutId: 'test', setId: 'execution');
      expect(result.isRight(), expected == null);
      expect(result.fold((failure) => failure.type, (_) => null), expected);
    });
  }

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
