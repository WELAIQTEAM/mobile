import 'package:dartz/dartz.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';

class LoadWorkoutHistoryUseCase {
  const LoadWorkoutHistoryUseCase(this._repository);

  final WorkoutHistoryRepository _repository;

  /// Loads inclusive calendar dates in the device's local time zone.
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final start = DateTime(fromDate.year, fromDate.month, fromDate.day);
    final endExclusive = DateTime(toDate.year, toDate.month, toDate.day + 1);
    final startedFromMs = start.millisecondsSinceEpoch;
    // The API upper bound is inclusive and cannot express sub-millisecond precision.
    final startedToMs = endExclusive.millisecondsSinceEpoch - 1;
    return loadRange(startedFromMs, startedToMs);
  }

  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> loadRange(int startedFromMs, int startedToMs) async {
    final workouts = <WorkoutHistory>[];
    while (true) {
      final result = await _repository.list(
        startedFromMs: startedFromMs,
        startedToMs: startedToMs,
        limit: 100,
        offset: workouts.length,
      );
      final failure = result.fold((f) => f, (_) => null);
      if (failure != null) return left(failure);
      final page = result.getOrElse(() => []);
      workouts.addAll(page);
      if (page.length < 100) return right(List.unmodifiable(workouts));
    }
  }
}
