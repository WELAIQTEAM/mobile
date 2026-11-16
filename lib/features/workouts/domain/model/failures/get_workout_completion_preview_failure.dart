import 'package:fitai/core/presentation/displayable_error.dart';

enum GetWorkoutCompletionPreviewFailureType { unknown }

class GetWorkoutCompletionPreviewFailure {
  const GetWorkoutCompletionPreviewFailure.unknown([this.cause])
    : type = GetWorkoutCompletionPreviewFailureType.unknown;

  final GetWorkoutCompletionPreviewFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetWorkoutCompletionPreviewFailure{type: $type, cause: $cause}';
}
