import 'package:fitai/core/presentation/displayable_error.dart';

enum SaveProfileFailureType { unknown }

class SaveProfileFailure {
  const SaveProfileFailure.unknown([this.cause])
    : type = SaveProfileFailureType.unknown;

  final SaveProfileFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'SaveProfileFailure{type: $type, cause: $cause}';
}
