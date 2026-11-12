import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/core/utils/date_time.dart';
import 'package:fitai/features/workouts/data/mappers/exercise_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';

class WorkoutSummaryJsonMapper {
  const WorkoutSummaryJsonMapper._();

  static List<WorkoutSummary> mapList(Object? data) => jsonArray(data).map(map).toList(growable: false);

  static WorkoutSummary map(Object? data) {
    final json = jsonObject(data);
    final date = json['scheduled_date'] as String?;
    return WorkoutSummary(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      status: requiredString(json, 'status'),
      scheduledDate: date == null ? null : DateTime.parse(date),
      startedAt: dateTimeFromMilliseconds(json['started_at_ms'] as int?),
      finishedAt: dateTimeFromMilliseconds(json['finished_at_ms'] as int?),
      notes: json['notes'] as String?,
      exercises: json['exercises'] == null ? const [] : ExerciseJsonMapper.mapList(json['exercises']),
    );
  }
}
