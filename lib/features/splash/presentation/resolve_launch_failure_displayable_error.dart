import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/presentation/auth_failure_displayable_error.dart';
import 'package:fitai/features/splash/domain/model/resolve_launch_failure.dart';

extension ResolveLaunchFailureDisplayableError on ResolveLaunchFailure {
  DisplayableError displayableError() => switch (cause) {
    AuthFailure authFailure => authFailure.displayableError(),
    _ => const DisplayableError(
      message: 'Не удалось определить состояние входа.',
    ),
  };
}
