import 'package:fitai/core/presentation/displayable_error.dart';

enum UpdateWorkoutExecutionNotesFailureType { unknown }

class UpdateWorkoutExecutionNotesFailure {
  const UpdateWorkoutExecutionNotesFailure.unknown([this.cause])
    : type = UpdateWorkoutExecutionNotesFailureType.unknown;

  final UpdateWorkoutExecutionNotesFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'UpdateWorkoutExecutionNotesFailure{type: $type, cause: $cause}';
}
