import 'package:fitai/core/domain/model/api_error.dart';

enum ChangeSelectedWorkoutExerciseFailureType { unknown }

class ChangeSelectedWorkoutExerciseFailure {
  const ChangeSelectedWorkoutExerciseFailure.unknown(this.error)
    : type = ChangeSelectedWorkoutExerciseFailureType.unknown;

  final ChangeSelectedWorkoutExerciseFailureType type;
  final ApiError error;
}
