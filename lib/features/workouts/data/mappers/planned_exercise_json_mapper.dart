import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/data/mappers/planned_set_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';

class PlannedExerciseJsonMapper {
  const PlannedExerciseJsonMapper._();

  static List<PlannedExercise> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static PlannedExercise map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['notes']);
    return PlannedExercise(
      id: requiredString(json, 'id'),
      exerciseId: requiredString(json, 'exercise_id'),
      position: requiredInt(json, 'position'),
      notes: json['notes'] as String?,
      sets: PlannedSetJsonMapper.mapList(json['sets']),
    );
  }
}
