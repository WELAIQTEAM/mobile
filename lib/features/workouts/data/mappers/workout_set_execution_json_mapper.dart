import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class WorkoutSetExecutionJsonMapper {
  const WorkoutSetExecutionJsonMapper._();

  static List<WorkoutSetExecution> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static WorkoutSetExecution map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['distance_m', 'duration_sec', 'planned_set_id', 'position', 'reps', 'set_kind', 'weight_kg']);
    return WorkoutSetExecution(
      id: requiredString(json, 'id'),
      plannedSetId: json['planned_set_id'] as String?,
      outcome: WorkoutSetOutcome.values.byName(requiredString(json, 'outcome')),
      kind: json['set_kind'] as String?,
      weightKg: optionalNumber(json, 'weight_kg'),
      durationSec: json['duration_sec'] as int?,
      distanceM: optionalNumber(json, 'distance_m'),
      position: json['position'] as int?,
      repetitions: json['reps'] as int?,
    );
  }
}
