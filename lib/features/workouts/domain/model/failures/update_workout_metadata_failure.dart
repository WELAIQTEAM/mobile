import 'package:fitai/core/presentation/displayable_error.dart';

enum UpdateWorkoutMetadataFailureType { unknown }

class UpdateWorkoutMetadataFailure {
  const UpdateWorkoutMetadataFailure.unknown([this.cause]) : type = UpdateWorkoutMetadataFailureType.unknown;

  final UpdateWorkoutMetadataFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'UpdateWorkoutMetadataFailure{type: $type, cause: $cause}';
}
