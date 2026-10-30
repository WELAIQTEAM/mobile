import 'package:fitai/core/presentation/displayable_error.dart';

enum GetWorkoutByIdFailureType { unknown }

class GetWorkoutByIdFailure {
  const GetWorkoutByIdFailure.unknown([this.cause])
    : type = GetWorkoutByIdFailureType.unknown;

  final GetWorkoutByIdFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetWorkoutByIdFailure{type: $type, cause: $cause}';
}
