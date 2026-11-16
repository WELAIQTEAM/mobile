import 'package:fitai/core/presentation/displayable_error.dart';

enum SkipWorkoutExerciseFailureType { unknown }

class SkipWorkoutExerciseFailure {
  const SkipWorkoutExerciseFailure.unknown([this.cause]) : type = SkipWorkoutExerciseFailureType.unknown;

  final SkipWorkoutExerciseFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'SkipWorkoutExerciseFailure{type: $type, cause: $cause}';
}
