import 'package:fitai/core/domain/model/api_error.dart';

enum SkipWorkoutExerciseFailureType { unknown }

class SkipWorkoutExerciseFailure {
  const SkipWorkoutExerciseFailure.unknown(this.error) : type = SkipWorkoutExerciseFailureType.unknown;

  final SkipWorkoutExerciseFailureType type;
  final ApiError error;
}
