import 'package:fitai/core/presentation/displayable_error.dart';

enum SelectWorkoutExerciseFailureType { unknown }

class SelectWorkoutExerciseFailure {
  const SelectWorkoutExerciseFailure.unknown([this.cause])
    : type = SelectWorkoutExerciseFailureType.unknown;

  final SelectWorkoutExerciseFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'SelectWorkoutExerciseFailure{type: $type, cause: $cause}';
}
