import 'package:fitai/core/presentation/displayable_error.dart';

enum StartWorkoutByIdFailureType { unknown }

class StartWorkoutByIdFailure {
  const StartWorkoutByIdFailure.unknown([this.cause])
    : type = StartWorkoutByIdFailureType.unknown;

  final StartWorkoutByIdFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'StartWorkoutByIdFailure{type: $type, cause: $cause}';
}
