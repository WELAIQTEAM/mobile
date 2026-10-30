import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';

class WorkoutSummaryJsonMapper {
  const WorkoutSummaryJsonMapper._();

  static List<WorkoutSummary> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static WorkoutSummary map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['finished_at_ms', 'notes', 'scheduled_date', 'started_at_ms']);
    final date = json['scheduled_date'] as String?;
    return WorkoutSummary(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      status: requiredString(json, 'status'),
      scheduledDate: date == null ? null : DateTime.parse(date),
      startedAtMs: json['started_at_ms'] as int?,
      finishedAtMs: json['finished_at_ms'] as int?,
      notes: json['notes'] as String?,
    );
  }
}
