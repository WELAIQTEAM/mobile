import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class WorkoutJsonMapper {
  const WorkoutJsonMapper._();

  static WorkoutSummary summary(Object? data) {
    final json = jsonObject(data);
    return WorkoutSummary(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      status: requiredString(json, 'status'),
      scheduledDate: _date(json['scheduled_date']),
      startedAtMs: json['started_at_ms'] as int?,
      finishedAtMs: json['finished_at_ms'] as int?,
      notes: json['notes'] as String?,
    );
  }

  static Workout workout(Object? data) {
    final json = jsonObject(data);
    final base = summary(json);
    return Workout(
      id: base.id,
      title: base.title,
      status: base.status,
      scheduledDate: base.scheduledDate,
      startedAtMs: base.startedAtMs,
      finishedAtMs: base.finishedAtMs,
      notes: base.notes,
      plan: jsonArray(
        json['plan'],
      ).map(plannedExercise).toList(growable: false),
    );
  }

  static PlannedExercise plannedExercise(Object? data) {
    final json = jsonObject(data);
    return PlannedExercise(
      id: requiredString(json, 'id'),
      exerciseId: requiredString(json, 'exercise_id'),
      position: requiredInt(json, 'position'),
      notes: json['notes'] as String?,
      sets: jsonArray(json['sets']).map(plannedSet).toList(growable: false),
    );
  }

  static PlannedSet plannedSet(Object? data) {
    final json = jsonObject(data);
    return PlannedSet(
      id: requiredString(json, 'id'),
      position: requiredInt(json, 'position'),
      kind: requiredString(json, 'set_kind'),
      minReps: json['min_reps'] as int?,
      maxReps: json['max_reps'] as int?,
      targetWeightKg: optionalNumber(json, 'target_weight_kg'),
      targetDurationSec: json['target_duration_sec'] as int?,
      targetDistanceM: optionalNumber(json, 'target_distance_m'),
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
