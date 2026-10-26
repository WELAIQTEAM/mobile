import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';

extension AuthFailureDisplayableError on AuthFailure {
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      AuthFailureType.configuration =>
        'Не настроены параметры Logto для выбранного стенда.',
      AuthFailureType.signIn =>
        'Не удалось войти через Logto. Попробуйте ещё раз.',
      AuthFailureType.session => 'Не удалось восстановить сеанс входа.',
      AuthFailureType.profile =>
        'Не удалось загрузить профиль. Попробуйте ещё раз.',
      AuthFailureType.accessToken => 'Не удалось получить токен доступа.',
    },
  );
}
