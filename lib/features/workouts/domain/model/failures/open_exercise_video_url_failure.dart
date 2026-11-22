enum OpenExerciseVideoUrlFailureType { unknown }

class OpenExerciseVideoUrlFailure {
  const OpenExerciseVideoUrlFailure.unknown(this.cause) : type = OpenExerciseVideoUrlFailureType.unknown;
  final OpenExerciseVideoUrlFailureType type;
  final Object cause;
}
