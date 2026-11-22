import 'package:fitai/core/domain/model/api_error.dart';

enum ReorderWorkoutExercisesFailureType { unknown }

class ReorderWorkoutExercisesFailure {
  const ReorderWorkoutExercisesFailure.unknown(this.error) : type = ReorderWorkoutExercisesFailureType.unknown;

  final ReorderWorkoutExercisesFailureType type;
  final ApiError error;
}
