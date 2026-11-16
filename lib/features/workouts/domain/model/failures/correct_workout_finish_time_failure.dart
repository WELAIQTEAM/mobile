import 'package:fitai/core/presentation/displayable_error.dart';

enum CorrectWorkoutFinishTimeFailureType { unknown }

class CorrectWorkoutFinishTimeFailure {
  const CorrectWorkoutFinishTimeFailure.unknown([this.cause]) : type = CorrectWorkoutFinishTimeFailureType.unknown;

  final CorrectWorkoutFinishTimeFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'CorrectWorkoutFinishTimeFailure{type: $type, cause: $cause}';
}
