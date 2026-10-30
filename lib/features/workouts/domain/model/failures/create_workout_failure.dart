import 'package:fitai/core/presentation/displayable_error.dart';

enum CreateWorkoutFailureType { unknown }

class CreateWorkoutFailure {
  const CreateWorkoutFailure.unknown([this.cause])
    : type = CreateWorkoutFailureType.unknown;

  final CreateWorkoutFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'CreateWorkoutFailure{type: $type, cause: $cause}';
}
