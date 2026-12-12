import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_url_failure.dart';
import 'dart:io';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/start_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_overview_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_video_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/open_exercise_video_use_case.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/load_workout_overview_failure_displayable_error.dart';
import 'package:flutter_test/flutter_test.dart';

class FailingWorkouts implements WorkoutRepository {
  FailingWorkouts(this.error);
  final ApiError error;
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async => left(GetWorkoutByIdFailure.unknown(error));
  @override
  Future<Either<StartWorkoutFailure, Workout>> start(WorkoutStartRequest request) async =>
      left(StartWorkoutFailure.unknown(error));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeWatch implements WatchSync {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FailingVideos implements ExerciseVideoRepository {
  int calls = 0;
  @override
  Future<Either<OpenExerciseVideoUrlFailure, Unit>> open(String url) async {
    calls++;
    return left(const OpenExerciseVideoUrlFailure.unknown());
  }
}

void main() {
  test('each use case keeps its own failure and API context', () async {
    const error = ApiError(
      type: ApiErrorType.response,
      code: 'workout.not_found',
      statusCode: 404,
      detail: 'private',
      meta: {'workoutId': 'abc'},
    );
    final repo = FailingWorkouts(error);
    final getFailure = (await GetWorkoutByIdUseCase(
      repo,
    ).execute('id')).fold((e) => e, (_) => throw StateError('expected failure'));
    final overviewFailure = (await LoadWorkoutOverviewUseCase(
      repo,
    ).execute('id')).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(getFailure.type, GetWorkoutByIdFailureType.unknown);
    expect(overviewFailure.type, LoadWorkoutOverviewFailureType.unknown);
    expect(identical(getFailure.error, error), isTrue);
    expect(identical(overviewFailure.error, error), isTrue);
    expect(getFailure.displayableError().message, 'Тренировка или её элемент не найдены.');
    expect(getFailure.displayableError().message, isNot(contains('private')));
  });

  test('empty workout id remains a distinct local error', () async {
    final repo = FailingWorkouts(const ApiError(type: ApiErrorType.unknown));
    final failure = (await LoadWorkoutOverviewUseCase(
      repo,
    ).execute('')).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(failure.type, LoadWorkoutOverviewFailureType.missingWorkoutId);
    expect(failure.displayableError().message, 'Тренировка не выбрана.');
  });

  test('invalid video URL remains distinct and does not call repository', () async {
    final repo = FailingVideos();
    final failure = (await OpenExerciseVideoUseCase(
      repo,
    ).execute('file:///tmp/video')).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(failure.type, OpenExerciseVideoFailureType.invalidUrl);
    expect(repo.calls, 0);
  });
  test('already started remains distinct and network cancellation stays silent', () async {
    const workout = Workout(templateId: 't', id: 'id', title: 'Workout', status: 'in_progress', plan: []);
    final scheduled = WorkoutTemplate(programId: 'p', templateId: 'id', title: 'Workout', plan: []);
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final pending = PendingWorkoutStarts('test', directory: () async => dir)..select('user');
    final useCase = StartWorkoutUseCase(
      FailingWorkouts(const ApiError(type: ApiErrorType.cancelled)),
      FakeWatch(),
      pending,
    );
    final local = (await useCase.execute(workout)).fold((e) => e, (_) => throw StateError('expected failure'));
    final network = (await useCase.execute(scheduled)).fold((e) => e, (_) => throw StateError('expected failure'));
    expect(local.type, StartWorkoutFailureType.alreadyStarted);
    expect(local.displayableError().message, 'Эту тренировку уже нельзя начать.');
    expect(network.type, StartWorkoutFailureType.unknown);
    expect(network.displayableError().cancelled, isTrue);
  });
}
