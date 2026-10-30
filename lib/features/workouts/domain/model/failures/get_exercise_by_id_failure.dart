import 'package:fitai/core/presentation/displayable_error.dart';

enum GetExerciseByIdFailureType { unknown }

class GetExerciseByIdFailure {
  const GetExerciseByIdFailure.unknown([this.cause])
    : type = GetExerciseByIdFailureType.unknown;

  final GetExerciseByIdFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetExerciseByIdFailure{type: $type, cause: $cause}';
}
