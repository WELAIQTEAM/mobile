import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_history_context_use_case.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

ProgressSet _set(String id, int day) => ProgressSet(
  id: id,
  workoutId: 'w$day',
  workoutTitle: 'Legs',
  workoutStartedAtMs: DateTime(2026, 11, day).millisecondsSinceEpoch,
  exercisePosition: 0,
  setPosition: 0,
  kind: 'working',
);

class _Progress extends Fake implements ProgressRepository {
  final requests = <String?>[];
  @override
  Future<Either<ListExerciseProgressSetsFailure, ProgressPageData<ProgressSet>>> sets(
    String exerciseId,
    ProgressPeriod period, {
    String? cursor,
  }) async {
    requests.add(cursor);
    if (cursor == 'a' && requests.length == 2) {
      return left(const ListExerciseProgressSetsFailure.unknown(ApiError(type: ApiErrorType.timeout)));
    }
    return right(switch (cursor) {
      null => ProgressPageData(items: [_set('1', 4), _set('1', 4)], nextCursor: 'a'),
      'a' => ProgressPageData(items: [_set('1', 4), _set('2', 1)], nextCursor: 'b'),
      _ => ProgressPageData(items: [_set('3', 1)], nextCursor: 'a'),
    });
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  final requests = <(DateTime, DateTime)>[];
  ApiError? failure;

  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    requests.add((fromDate, toDate));
    if (failure case final error?) return left(LoadWorkoutHistoryFailure.unknown(error));
    return right([
      for (final day in [1, 2, 4])
        WorkoutHistory(
          templateId: 't',
          id: 'w$day',
          title: 'Legs',
          startedAt: DateTime(2026, 11, day),
          finishedAt: DateTime(2026, 11, day, 1),
          exercises: [
            for (final (i, id) in ['squat', 'press', 'squat'].indexed)
              WorkoutHistoryExercise(
                id: '$i',
                exerciseId: id,
                outcome: WorkoutHistoryExerciseOutcome.performed,
                muscles: [ExerciseMuscle(muscleId: day == 2 ? 2 : i, profileKind: 'primary', displayPercentage: 100)],
                sets: const [
                  WorkoutHistorySet(id: 'skip', outcome: WorkoutSetOutcome.skipped),
                  WorkoutHistorySet(id: 'done', outcome: WorkoutSetOutcome.performed),
                ],
              ),
          ],
        ),
    ]);
  }
}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {
  int calls = 0;
  @override
  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> execute() async {
    if (++calls == 1) return left(const GetCatalogMusclesFailure.unknown(ApiError(type: ApiErrorType.timeout)));
    return right(const [
      CatalogMuscle(id: 0, name: 'Quads'),
      CatalogMuscle(id: 1, name: 'Chest'),
      CatalogMuscle(id: 2, name: 'Glutes'),
    ]);
  }
}

void main() {
  test('Overlapping pages skip duplicates, retry a failed page and stop at an earlier cursor', () async {
    final repo = _Progress();
    final list = ListExerciseProgressSetsUseCase(repo);
    Future<ExerciseProgressSetsPage?> load([ExerciseProgressSetsPage? page]) async {
      final result = await list.execute(
        'squat',
        ProgressPeriod.allTime,
        cursor: page?.next,
        previous: page?.sets ?? const [],
      );
      return result.getSuccess();
    }

    final first = (await load())!;
    expect(first.sets, hasLength(1));
    expect(await load(first), isNull);
    final second = (await load(first))!;
    expect(second.added.single.id, '2');
    final last = (await load(second))!;
    expect(last.sets.map((set) => set.id), ['1', '2', '3']);
    expect(last.next, isNull);
    expect(repo.requests, [null, 'a', 'a', 'b']);
  });

  test('History counts repeated rows only for workouts on the page and retries missing muscle names', () async {
    final history = _History();
    final muscles = _Muscles();
    final context = LoadExerciseHistoryContextUseCase(history, muscles);
    await context.execute('squat', []);
    expect(history.requests, isEmpty);
    expect(muscles.calls, 0);
    final sets = [_set('a', 4), _set('b', 1), _set('c', 4)];
    final first = (await context.execute('squat', sets)).getSuccess()!;
    expect(history.requests.single, (DateTime(2026, 11, 1), DateTime(2026, 11, 4)));
    expect(first.skippedByWorkout, {'w1': 2, 'w4': 2});
    expect(first.muscles, isEmpty);
    final retry = (await context.execute('squat', sets)).getSuccess()!;
    expect(retry.muscles, ['Quads', 'Glutes']);
    await context.execute('squat', sets);
    expect(muscles.calls, 2);
    const error = ApiError(type: ApiErrorType.cancelled);
    history.failure = error;
    expect((await context.execute('squat', sets)).getFailure()?.error, same(error));
  });
}
