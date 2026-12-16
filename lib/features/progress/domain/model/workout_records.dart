import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

/// Feed workouts in chronological order, including those before the selected period.
class WorkoutRecords {
  final _best = <({String id, String unit}), num>{};

  List<PersonalRecord> add(WorkoutHistory workout) {
    final session = <({String id, String unit}), PersonalRecord>{};
    for (final exercise in workout.exercises) {
      final id = exercise.exerciseId;
      if (id == null) continue;
      for (final set in exercise.sets) {
        if (set.outcome != WorkoutSetOutcome.performed) continue;
        final (value, unit) = switch ((set.weightKg, set.distanceM, set.durationSec)) {
          (final kg?, _, _) => (kg, 'kg'),
          (_, final metres?, _) => (metres, 'm'),
          (_, _, final seconds?) => (seconds, 's'),
          _ => (set.repetitions ?? 0, 'reps'),
        };
        final key = (id: id, unit: unit);
        final previous = _best[key];
        if (value <= (session[key]?.value ?? 0)) continue;
        session[key] = (
          exerciseId: id,
          exerciseName: exercise.name,
          date: workout.startedAt,
          value: value,
          unit: unit,
          repetitions: unit == 'kg' ? set.repetitions : null,
          previous: previous,
        );
      }
    }
    final records = <PersonalRecord>[];
    for (final entry in session.entries) {
      final record = entry.value;
      if (record.value <= (record.previous ?? 0)) continue;
      _best[entry.key] = record.value;
      records.add(record);
    }
    return records;
  }
}
