import 'package:fitai/core/presentation/displayable_error.dart';

class SignOutFailure {
  const SignOutFailure([this.cause]);

  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выйти. Попробуйте ещё раз.',
  );
}
