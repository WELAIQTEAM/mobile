import 'package:fitai/core/domain/model/api_error.dart';

enum CancelWorkoutExerciseSelectionFailureType { unknown }

class CancelWorkoutExerciseSelectionFailure {
  const CancelWorkoutExerciseSelectionFailure.unknown(this.error)
    : type = CancelWorkoutExerciseSelectionFailureType.unknown;

  final CancelWorkoutExerciseSelectionFailureType type;
  final ApiError error;
}
