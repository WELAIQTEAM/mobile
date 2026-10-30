import 'package:fitai/core/presentation/displayable_error.dart';

enum UpdateWorkoutSetFailureType { unknown }

class UpdateWorkoutSetFailure {
  const UpdateWorkoutSetFailure.unknown([this.cause])
    : type = UpdateWorkoutSetFailureType.unknown;

  final UpdateWorkoutSetFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'UpdateWorkoutSetFailure{type: $type, cause: $cause}';
}
