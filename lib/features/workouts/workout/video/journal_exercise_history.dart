import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/presentation/progress_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class ExerciseSession {
  const ExerciseSession(this.id, this.date, this.title, this.sets, {this.skipped = false});
  final String id, title;
  final DateTime date;
  final List<WorkoutHistorySet> sets;
  final bool skipped;
  String get dateLabel => journalEditorDate(date);
  Iterable<WorkoutHistorySet> get performed => sets.where((s) => s.outcome == WorkoutSetOutcome.performed);
}

typedef JournalHistory = ({List<ExerciseSession> sessions, String? bestWorkoutId});

class JournalExerciseHistory {
  JournalExerciseHistory(this._history, this._progress);
  final WorkoutHistoryRepository _history;
  final LoadExerciseProgressUseCase _progress;

  // This service belongs to one workout ViewModel. All exercises scan the same history pages.
  final _pages = <(String, int, int), Future<List<WorkoutHistory>>>{};

  Future<List<WorkoutHistory>> _page(String workoutId, DateTime before, int offset, int limit) {
    final key = (workoutId, before.millisecondsSinceEpoch, offset);
    return _pages.putIfAbsent(key, () async {
      try {
        final response = await _history.list(startedFromMs: 0, startedToMs: key.$2, limit: limit, offset: offset);
        return response.fold<List<WorkoutHistory>>((error) => throw error.displayableError(), (rows) => rows);
      } catch (_) {
        _pages.remove(key);
        rethrow;
      }
    });
  }

  Future<JournalHistory> load(
    String exerciseId,
    String currentId,
    DateTime before, {
    void Function(DisplayableError)? onBestError,
  }) async {
    final sessions = <ExerciseSession>[];
    const limit = 25;
    for (var offset = 0; sessions.length < 5; offset += limit) {
      final workouts = await _page(currentId, before, offset, limit);
      for (final workout in workouts) {
        if (workout.id == currentId) continue;
        final entries = workout.exercises
            .where((e) => e.exerciseId == exerciseId && e.outcome != WorkoutHistoryExerciseOutcome.pending)
            .toList();
        if (entries.isEmpty) continue;
        sessions.add(
          ExerciseSession(workout.id, workout.startedAt, workout.title, [
            for (final entry in entries) ...entry.sets,
          ], skipped: entries.every((e) => e.outcome == WorkoutHistoryExerciseOutcome.skipped)),
        );
        if (sessions.length == 5) break;
      }
      if (workouts.length < limit) break;
    }
    String? best;
    if (sessions.any((s) => s.performed.isNotEmpty)) {
      final progress = await _progress.execute(exerciseId, ProgressPeriod.allTime);
      best = progress.fold((e) {
        onBestError?.call(e.displayableError());
        return null;
      }, (details) => details.personalBest?.workoutId);
    }
    return (sessions: sessions, bestWorkoutId: best);
  }
}

String historyNumber(num n) => n == n.truncate() ? n.truncate().toString() : n.toString();

({String value, String unit}) exerciseResult(num? kg, int? reps, int? seconds, num? meters) {
  if (kg != null && kg > 0) return (value: historyNumber(kg), unit: reps == null ? 'kg' : 'kg × $reps');
  if (seconds != null) return (value: '$seconds', unit: 's');
  if (meters != null) return (value: historyNumber(meters), unit: 'm');
  return (value: reps?.toString() ?? '—', unit: reps == null ? '' : 'reps');
}
