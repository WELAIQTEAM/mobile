import 'package:fitai/core/presentation/displayable_error.dart';

enum ChangeSelectedWorkoutExerciseFailureType { unknown }

class ChangeSelectedWorkoutExerciseFailure {
  const ChangeSelectedWorkoutExerciseFailure.unknown([this.cause])
    : type = ChangeSelectedWorkoutExerciseFailureType.unknown;

  final ChangeSelectedWorkoutExerciseFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'ChangeSelectedWorkoutExerciseFailure{type: $type, cause: $cause}';
}
