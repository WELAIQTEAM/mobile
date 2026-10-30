import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';

class ExerciseMuscleJsonMapper {
  const ExerciseMuscleJsonMapper._();

  static List<ExerciseMuscle> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static ExerciseMuscle map(Object? data) {
    final json = jsonObject(data);
    final percentage = json['display_percentage'];
    if (percentage is! num) {
      throw const FormatException('Expected numeric field: display_percentage.');
    }
    return ExerciseMuscle(
      muscleId: requiredInt(json, 'muscle_id'),
      profileKind: requiredString(json, 'profile_kind'),
      displayPercentage: percentage,
    );
  }
}
