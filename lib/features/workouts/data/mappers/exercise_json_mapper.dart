import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/data/mappers/exercise_muscle_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';

class ExerciseJsonMapper {
  const ExerciseJsonMapper._();
  static List<Exercise> mapList(Object? data) => jsonArray(data).map(exercise).toList(growable: false);

  static Exercise exercise(Object? data) {
    final json = jsonObject(data);
    return Exercise(
      id: requiredString(json, 'id'),
      name: requiredString(json, 'name'),
      measurementType: requiredString(json, 'measurement_type'),
      categoryId: requiredInt(json, 'category_id'),
      sourceId: json['source_id'] as int?,
      muscles: ExerciseMuscleJsonMapper.mapList(json['muscles']),
      imageUrl: json['img_url'] as String?,
      description: json['description'] as String?,
      warning: json['warning'] as String?,
      instructionText: json['instruction_text'] as String?,
      videoUrl: json['video_url'] as String?,
    );
  }
}
