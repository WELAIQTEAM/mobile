import 'package:fitai/core/domain/model/api_error.dart';

enum CorrectSkippedWorkoutExerciseFailureType { unknown }

class CorrectSkippedWorkoutExerciseFailure {
  const CorrectSkippedWorkoutExerciseFailure.unknown(this.error)
    : type = CorrectSkippedWorkoutExerciseFailureType.unknown;

  final CorrectSkippedWorkoutExerciseFailureType type;
  final ApiError error;
}
