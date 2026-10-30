import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/pending_set.dart';

class PendingSetJsonMapper {
  const PendingSetJsonMapper._();

  static List<PendingSet> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static PendingSet map(Object? data) {
    final json = jsonObject(data);
    return PendingSet(
      exerciseExecutionId: requiredString(json, 'exercise_execution_id'),
      plannedSetId: requiredString(json, 'planned_set_id'),
    );
  }
}
