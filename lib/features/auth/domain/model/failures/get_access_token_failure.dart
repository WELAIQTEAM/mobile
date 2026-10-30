import 'package:fitai/core/presentation/displayable_error.dart';

enum GetAccessTokenFailureType { unknown }

class GetAccessTokenFailure {
  const GetAccessTokenFailure.unknown([this.cause])
    : type = GetAccessTokenFailureType.unknown;

  final GetAccessTokenFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetAccessTokenFailure{type: $type, cause: $cause}';
}
