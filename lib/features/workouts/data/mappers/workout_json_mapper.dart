import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/data/mappers/exercise_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/planned_exercise_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_exercise_execution_json_mapper.dart';
import 'package:fitai/features/workouts/data/mappers/workout_summary_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class WorkoutJsonMapper {
  const WorkoutJsonMapper._();

  static Workout map(Object? data) {
    final json = jsonObject(data);
    final base = WorkoutSummaryJsonMapper.map(json);
    return Workout(
      id: base.id,
      title: base.title,
      status: base.status,
      scheduledDate: base.scheduledDate,
      startedAt: base.startedAt,
      finishedAt: base.finishedAt,
      notes: base.notes,
      plan: PlannedExerciseJsonMapper.mapList(json['plan']),
      executions: WorkoutExerciseExecutionJsonMapper.mapList(json['executions']),
      exercises: json['exercises'] == null ? const [] : ExerciseJsonMapper.mapList(json['exercises']),
    );
  }

  static String dateToJson(DateTime date) => date.toIso8601String().split('T').first;
}
