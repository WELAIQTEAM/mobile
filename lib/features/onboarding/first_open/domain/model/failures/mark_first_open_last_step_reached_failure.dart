import 'package:fitai/core/presentation/displayable_error.dart';

enum MarkFirstOpenLastStepReachedFailureType { unknown }

class MarkFirstOpenLastStepReachedFailure {
  const MarkFirstOpenLastStepReachedFailure.unknown([this.cause])
    : type = MarkFirstOpenLastStepReachedFailureType.unknown;

  final MarkFirstOpenLastStepReachedFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'MarkFirstOpenLastStepReachedFailure{type: $type, cause: $cause}';
}
