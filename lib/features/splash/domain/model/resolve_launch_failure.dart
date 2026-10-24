import 'package:fitai/core/domain/model/displayable_error.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';

enum ResolveLaunchFailureType { authentication, firstOpenState }

class ResolveLaunchFailure implements HasDisplayableError {
  const ResolveLaunchFailure(this.type, [this.cause]);

  final ResolveLaunchFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() => switch (cause) {
    AuthFailure authFailure => authFailure.displayableError(),
    _ => const DisplayableError(
      message: 'Не удалось определить состояние входа.',
    ),
  };
}
