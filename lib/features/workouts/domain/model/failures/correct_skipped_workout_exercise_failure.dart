import 'package:fitai/core/presentation/displayable_error.dart';

enum CorrectSkippedWorkoutExerciseFailureType { unknown }

class CorrectSkippedWorkoutExerciseFailure {
  const CorrectSkippedWorkoutExerciseFailure.unknown([this.cause])
    : type = CorrectSkippedWorkoutExerciseFailureType.unknown;

  final CorrectSkippedWorkoutExerciseFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'CorrectSkippedWorkoutExerciseFailure{type: $type, cause: $cause}';
}
