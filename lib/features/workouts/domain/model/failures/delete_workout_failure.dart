import 'package:fitai/core/presentation/displayable_error.dart';

enum DeleteWorkoutFailureType { unknown }

class DeleteWorkoutFailure {
  const DeleteWorkoutFailure.unknown([this.cause]) : type = DeleteWorkoutFailureType.unknown;

  final DeleteWorkoutFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'DeleteWorkoutFailure{type: $type, cause: $cause}';
}
