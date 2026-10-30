import 'package:fitai/core/presentation/displayable_error.dart';

enum GetProfileFailureType { unknown }

class GetProfileFailure {
  const GetProfileFailure.unknown([this.cause])
    : type = GetProfileFailureType.unknown;

  final GetProfileFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetProfileFailure{type: $type, cause: $cause}';
}
