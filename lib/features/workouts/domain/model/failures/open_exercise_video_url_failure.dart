enum OpenExerciseVideoUrlFailureType { unknown }

class OpenExerciseVideoUrlFailure {
  const OpenExerciseVideoUrlFailure.unknown() : type = OpenExerciseVideoUrlFailureType.unknown;
  final OpenExerciseVideoUrlFailureType type;
}
