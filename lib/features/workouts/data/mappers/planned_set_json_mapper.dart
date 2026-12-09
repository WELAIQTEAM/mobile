import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';

class PlannedSetJsonMapper {
  const PlannedSetJsonMapper._();

  static List<PlannedSet> mapList(Object? data) => jsonArray(data).map(map).toList(growable: false);

  static PlannedSet map(Object? data) {
    final json = jsonObject(data);
    return PlannedSet(
      id: requiredString(json, 'id'),
      position: requiredInt(json, 'position'),
      kind: requiredString(json, 'set_kind'),
      minReps: (json['reps'] ?? json['min_reps']) as int?,
      maxReps: (json['reps'] ?? json['max_reps']) as int?,
      targetWeightKg: optionalNumber(json, 'target_weight_kg'),
      targetDurationSec: json['target_duration_sec'] as int?,
      targetDistanceM: optionalNumber(json, 'target_distance_m'),
    );
  }
}
