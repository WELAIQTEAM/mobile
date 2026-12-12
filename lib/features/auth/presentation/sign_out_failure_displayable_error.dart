import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';

extension SignOutFailureDisplayableError on SignOutFailure {
  DisplayableError displayableError() => switch (type) {
    SignOutFailureType.unknown => const DisplayableError(message: 'Не удалось выйти. Попробуйте ещё раз.'),
    SignOutFailureType.browserCancelled => const DisplayableError(message: '', cancelled: true),
    SignOutFailureType.browserFailed => const DisplayableError(
      message: 'Вы вышли из WELAIQ. Не удалось подтвердить завершение сеанса в браузере.',
    ),
  };
}
