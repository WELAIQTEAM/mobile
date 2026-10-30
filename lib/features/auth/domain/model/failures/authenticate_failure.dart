import 'package:fitai/core/presentation/displayable_error.dart';

enum AuthenticateFailureType { unknown }

class AuthenticateFailure {
  const AuthenticateFailure.unknown([this.cause])
    : type = AuthenticateFailureType.unknown;

  final AuthenticateFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'AuthenticateFailure{type: $type, cause: $cause}';
}
