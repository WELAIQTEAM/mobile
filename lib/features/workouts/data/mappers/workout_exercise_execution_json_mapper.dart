import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/data/mappers/workout_set_execution_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';

class WorkoutExerciseExecutionJsonMapper {
  const WorkoutExerciseExecutionJsonMapper._();

  static List<WorkoutExerciseExecution> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static WorkoutExerciseExecution map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['actual_exercise_id', 'notes', 'planned_exercise_id', 'position']);
    return WorkoutExerciseExecution(
      id: requiredString(json, 'id'),
      plannedExerciseId: json['planned_exercise_id'] as String?,
      actualExerciseId: json['actual_exercise_id'] as String?,
      outcome: requiredString(json, 'outcome'),
      position: json['position'] as int?,
      notes: json['notes'] as String?,
      sets: WorkoutSetExecutionJsonMapper.mapList(json['sets']),
    );
  }
}
