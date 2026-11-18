import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/data/mappers/planned_set_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';

class PlannedExerciseJsonMapper {
  const PlannedExerciseJsonMapper._();

  static List<PlannedExercise> mapList(Object? data) => jsonArray(data).map(map).toList(growable: false);

  static PlannedExercise map(Object? data) {
    final json = jsonObject(data);
    return PlannedExercise(
      id: requiredString(json, 'id'),
      exerciseId: requiredString(json, 'exercise_id'),
      position: requiredInt(json, 'position'),
      restSeconds: json['rest_seconds'] == null ? 0 : requiredInt(json, 'rest_seconds'),
      notes: json['notes'] as String?,
      supersetId: json['superset_id'] as String?,
      sets: PlannedSetJsonMapper.mapList(json['sets']),
    );
  }
}
