import 'package:fitai/core/domain/model/api_error.dart';

enum SelectWorkoutExerciseFailureType { unknown }

class SelectWorkoutExerciseFailure {
  const SelectWorkoutExerciseFailure.unknown(this.error) : type = SelectWorkoutExerciseFailureType.unknown;

  final SelectWorkoutExerciseFailureType type;
  final ApiError error;
}
