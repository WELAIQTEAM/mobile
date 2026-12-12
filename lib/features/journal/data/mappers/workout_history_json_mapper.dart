import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/data/mappers/exercise_muscle_json_mapper.dart';

class WorkoutHistoryJsonMapper {
  const WorkoutHistoryJsonMapper._();

  static List<WorkoutHistory> mapList(Object? data) => List.unmodifiable(jsonArray(data).map(_workout));

  static WorkoutHistory _workout(Object? data) {
    final json = jsonObject(data);
    return WorkoutHistory(
      programId: json['program_id'] as String?,
      templateId: requiredString(json, 'template_id'),
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      startedAt: DateTime.fromMillisecondsSinceEpoch(requiredInt(json, 'started_at_ms')),
      finishedAt: DateTime.fromMillisecondsSinceEpoch(requiredInt(json, 'finished_at_ms')),
      exercises: List.unmodifiable(jsonArray(json['exercises']).map(_exercise)),
    );
  }

  static WorkoutHistoryExercise _exercise(Object? data) {
    final json = jsonObject(data);
    return WorkoutHistoryExercise(
      id: requiredString(json, 'id'),
      exerciseId: json['exercise_id'] as String?,
      name: json['name'] as String?,
      outcome: WorkoutHistoryExerciseOutcome.values.byName(requiredString(json, 'outcome')),
      position: json['position'] as int?,
      muscles: List.unmodifiable(ExerciseMuscleJsonMapper.mapList(json['muscles'] ?? const [])),
      sets: List.unmodifiable(jsonArray(json['sets']).map(_set)),
    );
  }

  static WorkoutHistorySet _set(Object? data) {
    final json = jsonObject(data);
    final kind = json['kind'] as String?;
    return WorkoutHistorySet(
      id: requiredString(json, 'id'),
      outcome: WorkoutSetOutcome.values.byName(requiredString(json, 'outcome')),
      position: json['position'] as int?,
      kind: kind == null ? null : WorkoutHistorySetKind.values.byName(kind),
      weightKg: optionalNumber(json, 'weight_kg'),
      repetitions: json['reps'] as int?,
      durationSec: json['duration_sec'] as int?,
      distanceM: optionalNumber(json, 'distance_m'),
    );
  }
}
