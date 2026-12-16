import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_exercise_history_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_history.dart';

typedef _HistoryPage = Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>;

class LoadWorkoutExerciseHistoryUseCase {
  LoadWorkoutExerciseHistoryUseCase(this._history, this._progress);

  static const _pageSize = 25;
  static const _sessionLimit = 5;
  final WorkoutHistoryRepository _history;
  final LoadExerciseProgressUseCase _progress;

  // One instance per active workout. Exercises share pending and successful pages.
  final _pages = <(String, int, int), Future<_HistoryPage>>{};

  Future<_HistoryPage> _page(String workoutId, DateTime before, int offset) {
    final key = (workoutId, before.millisecondsSinceEpoch, offset);
    return _pages.putIfAbsent(key, () async {
      try {
        final response = await _history.list(startedFromMs: 0, startedToMs: key.$2, limit: _pageSize, offset: offset);
        if (response.isLeft()) _pages.remove(key);
        return response;
      } catch (_) {
        _pages.remove(key);
        rethrow;
      }
    });
  }

  Future<Either<LoadWorkoutExerciseHistoryFailure, JournalHistory>> execute(
    String exerciseId,
    String currentId,
    DateTime before,
  ) async {
    final sessions = <ExerciseSession>[];
    for (var offset = 0; sessions.length < _sessionLimit; offset += _pageSize) {
      final page = await _page(currentId, before, offset);
      final failure = page.getFailure();
      if (failure != null) return left(LoadWorkoutExerciseHistoryFailure.fromHistory(failure));
      final workouts = page.getOrElse(() => const []);
      for (final workout in workouts) {
        if (workout.id == currentId) continue;
        final entries = workout.exercises
            .where((e) => e.exerciseId == exerciseId && e.outcome != WorkoutHistoryExerciseOutcome.pending)
            .toList();
        if (entries.isEmpty) continue;
        sessions.add(
          ExerciseSession(
            workout.id,
            workout.startedAt,
            workout.title,
            List.unmodifiable(entries.expand((e) => e.sets)),
            skipped: entries.every((e) => e.outcome == WorkoutHistoryExerciseOutcome.skipped),
          ),
        );
        if (sessions.length == _sessionLimit) break;
      }
      if (workouts.length < _pageSize) break;
    }
    String? best;
    if (sessions.any((s) => s.performed.isNotEmpty)) {
      final progress = await _progress.execute(exerciseId, ProgressPeriod.allTime);
      best = progress.fold((_) => null, (details) => details.personalBest?.workoutId);
    }
    return right((sessions: List<ExerciseSession>.unmodifiable(sessions), bestWorkoutId: best));
  }
}
