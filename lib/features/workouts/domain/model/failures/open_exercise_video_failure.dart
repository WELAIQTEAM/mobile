enum OpenExerciseVideoFailureType { invalidUrl, unknown }

class OpenExerciseVideoFailure {
  const OpenExerciseVideoFailure.invalidUrl() : type = OpenExerciseVideoFailureType.invalidUrl;
  const OpenExerciseVideoFailure.unknown() : type = OpenExerciseVideoFailureType.unknown;
  final OpenExerciseVideoFailureType type;
}
