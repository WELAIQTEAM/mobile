import 'package:dartz/dartz.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:flutter_test/flutter_test.dart';

class _History extends Fake implements WorkoutHistoryRepository {
  final offsets = <int>[];
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> list({
    required int startedFromMs,
    required int startedToMs,
    int limit = 100,
    int offset = 0,
  }) async {
    offsets.add(offset);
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

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  test('Collects five previous matching workouts across pages and includes skipped exercises', () async {
    final repository = _History();
    final loader = JournalExerciseHistory(repository, _Progress());
    final before = DateTime(2026, 12);
    final results = await Future.wait([loader.load('selected', '22', before), loader.load('other', '22', before)]);
    final history = results.first;
    expect(results.last.sessions.map((s) => s.id), ['0', '1', '2', '3', '4']);
    expect(repository.offsets, [0, 25]);
    expect(history.sessions.map((s) => s.id), ['21', '23', '24', '25', '26']);
    expect(history.sessions.every((s) => s.skipped), isTrue);
    expect(history.bestWorkoutId, isNull);
  });
}
