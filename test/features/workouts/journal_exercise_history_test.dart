import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_progress_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_exercise_history_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_exercise_history_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_history_failure_displayable_error.dart';
import 'package:flutter_test/flutter_test.dart';

class _History extends Fake implements WorkoutHistoryRepository {
  final offsets = <int>[];
  final cutoffs = <int>[];
  LoadWorkoutHistoryFailure? failure;
  List<WorkoutHistory>? rows;
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> list({
    required int startedFromMs,
    required int startedToMs,
    int limit = 100,
    int offset = 0,
  }) async {
    offsets.add(offset);
    cutoffs.add(startedToMs);
    if (failure != null) return left(failure!);
    if (rows != null) return right(rows!);
    return right(
      List.generate(limit, (i) {
        final n = offset + i;
        return WorkoutHistory(
          templateId: 't',
          id: '$n',
          title: 'Session $n',
          startedAt: DateTime(2026, 11, 28 - n),
          finishedAt: DateTime(2026, 11, 28 - n, 1),
          exercises: [
            WorkoutHistoryExercise(
              id: 'entry-$n',
              exerciseId: n < 21 ? 'other' : 'selected',
              outcome: WorkoutHistoryExerciseOutcome.skipped,
              sets: const [],
            ),
          ],
        );
      }),
    );
  }
}

class _Progress extends Fake implements LoadExerciseProgressUseCase {
  final requests = <(String, ProgressPeriod)>[];
  bool fail = false;

  @override
  Future<Either<LoadExerciseProgressFailure, ExerciseProgressDetails>> execute(
    String exerciseId,
    ProgressPeriod period,
  ) async {
    requests.add((exerciseId, period));
    if (fail) return left(const LoadExerciseProgressFailure.unknown(ApiError(type: ApiErrorType.network)));
    return right(
      const ExerciseProgressDetails(
        exercise: ExerciseProgress(
          id: 'selected',
          name: 'Run',
          metric: ProgressMetric(type: 'distance', unit: 'm'),
          chart: [],
        ),
        workoutCount: 1,
        personalBest: ProgressBest(setId: 'logged', workoutId: 'previous'),
      ),
    );
  }
}

void main() {
  test('Collects five previous matching workouts across pages and includes skipped exercises', () async {
    final repository = _History();
    final progress = _Progress();
    final loader = LoadWorkoutExerciseHistoryUseCase(repository, progress);
    final before = DateTime(2026, 12);
    final results = await Future.wait([
      loader.execute('selected', '22', before),
      loader.execute('other', '22', before),
    ]);
    final history = results.first.getSuccess()!;
    expect(results.last.getSuccess()!.sessions.map((s) => s.id), ['0', '1', '2', '3', '4']);
    expect(repository.offsets, [0, 25]);
    expect(repository.cutoffs, everyElement(before.millisecondsSinceEpoch));
    expect(progress.requests, isEmpty);
    expect(history.sessions.map((s) => s.id), ['21', '23', '24', '25', '26']);
    expect(history.sessions.every((s) => s.skipped), isTrue);
    expect(history.bestWorkoutId, isNull);
  });

  test('A cancelled history request remains silent when mapped for presentation', () {
    const error = ApiError(type: ApiErrorType.cancelled);
    final failure = LoadWorkoutExerciseHistoryFailure.fromHistory(const LoadWorkoutHistoryFailure.unknown(error));
    expect(failure.type, LoadWorkoutExerciseHistoryFailureType.unknown);
    expect(failure.displayableError().cancelled, isTrue);
  });

  test('A failed history page can be retried and keeps the original query error', () async {
    const error = ApiError(type: ApiErrorType.response, code: 'invalid_query');
    final repository = _History()..failure = const LoadWorkoutHistoryFailure.invalidQuery(error);
    final loader = LoadWorkoutExerciseHistoryUseCase(repository, _Progress());
    final before = DateTime(2026, 12);
    final failure = (await loader.execute('other', 'current', before)).getFailure()!;
    expect(failure.type, LoadWorkoutExerciseHistoryFailureType.invalidQuery);
    expect(failure.error, same(error));
    expect(failure.displayableError().code, error.code);
    repository.failure = null;
    expect((await loader.execute('other', 'current', before)).getSuccess()!.sessions, hasLength(5));
    expect(repository.offsets, [0, 0]);
  });

  test('Merges repeated exercises, ignores pending rows and keeps sessions if personal best is unavailable', () async {
    final before = DateTime(2026, 12);
    final repository = _History()
      ..rows = [
        WorkoutHistory(
          templateId: 't',
          id: 'previous',
          title: 'Run',
          startedAt: DateTime(2026, 11, 30),
          finishedAt: DateTime(2026, 11, 30, 1),
          exercises: const [
            WorkoutHistoryExercise(
              id: 'one',
              exerciseId: 'selected',
              outcome: WorkoutHistoryExerciseOutcome.skipped,
              sets: [WorkoutHistorySet(id: 'skip', outcome: WorkoutSetOutcome.skipped)],
            ),
            WorkoutHistoryExercise(
              id: 'two',
              exerciseId: 'selected',
              outcome: WorkoutHistoryExerciseOutcome.pending,
              sets: [WorkoutHistorySet(id: 'ignore', outcome: WorkoutSetOutcome.skipped)],
            ),
            WorkoutHistoryExercise(
              id: 'three',
              exerciseId: 'selected',
              outcome: WorkoutHistoryExerciseOutcome.performed,
              sets: [WorkoutHistorySet(id: 'logged', outcome: WorkoutSetOutcome.performed, distanceM: 400.5)],
            ),
          ],
        ),
      ];
    final progress = _Progress();
    final loader = LoadWorkoutExerciseHistoryUseCase(repository, progress);
    final history = (await loader.execute('selected', 'current', before)).getSuccess()!;
    expect(progress.requests, [('selected', ProgressPeriod.allTime)]);
    expect(history.bestWorkoutId, 'previous');
    expect(history.sessions.single.skipped, isFalse);
    expect(history.sessions.single.sets.map((set) => set.id), ['skip', 'logged']);
    progress.fail = true;
    final fallback = (await loader.execute('selected', 'current', before)).getSuccess()!;
    expect(fallback.bestWorkoutId, isNull);
    expect(fallback.sessions.single.performed.single.distanceM, 400.5);
    expect(repository.offsets, [0]);
  });
}
