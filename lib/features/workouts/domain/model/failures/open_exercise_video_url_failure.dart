import 'package:fitai/core/presentation/displayable_error.dart';

enum OpenExerciseVideoUrlFailureType { unknown }

class OpenExerciseVideoUrlFailure {
  const OpenExerciseVideoUrlFailure.unknown([this.cause])
    : type = OpenExerciseVideoUrlFailureType.unknown;

  final OpenExerciseVideoUrlFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'OpenExerciseVideoUrlFailure{type: $type, cause: $cause}';
}
