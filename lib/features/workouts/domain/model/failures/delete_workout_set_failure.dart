import 'package:fitai/core/presentation/displayable_error.dart';

enum DeleteWorkoutSetFailureType { unknown }

class DeleteWorkoutSetFailure {
  const DeleteWorkoutSetFailure.unknown([this.cause])
    : type = DeleteWorkoutSetFailureType.unknown;

  final DeleteWorkoutSetFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'DeleteWorkoutSetFailure{type: $type, cause: $cause}';
}
