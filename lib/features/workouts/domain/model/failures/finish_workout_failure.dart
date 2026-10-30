import 'package:fitai/core/presentation/displayable_error.dart';

enum FinishWorkoutFailureType { unknown }

class FinishWorkoutFailure {
  const FinishWorkoutFailure.unknown([this.cause])
    : type = FinishWorkoutFailureType.unknown;

  final FinishWorkoutFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'FinishWorkoutFailure{type: $type, cause: $cause}';
}
