import 'package:fitai/core/presentation/displayable_error.dart';

enum GetFirstOpenLastStepReachedFailureType { unknown }

class GetFirstOpenLastStepReachedFailure {
  const GetFirstOpenLastStepReachedFailure.unknown([this.cause])
    : type = GetFirstOpenLastStepReachedFailureType.unknown;

  final GetFirstOpenLastStepReachedFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'GetFirstOpenLastStepReachedFailure{type: $type, cause: $cause}';
}
