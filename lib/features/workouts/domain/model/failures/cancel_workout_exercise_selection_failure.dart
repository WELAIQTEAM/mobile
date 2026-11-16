import 'package:fitai/core/presentation/displayable_error.dart';

enum CancelWorkoutExerciseSelectionFailureType { unknown }

class CancelWorkoutExerciseSelectionFailure {
  const CancelWorkoutExerciseSelectionFailure.unknown([this.cause])
    : type = CancelWorkoutExerciseSelectionFailureType.unknown;

  final CancelWorkoutExerciseSelectionFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'CancelWorkoutExerciseSelectionFailure{type: $type, cause: $cause}';
}
