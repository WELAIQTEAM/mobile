import 'package:fitai/core/domain/model/displayable_error.dart';

enum AuthFailureType {
  configuration,
  signIn,
  session,
  profile,
  accessToken,
  refreshToken,
  tokenStorage,
}

class AuthFailure implements HasDisplayableError {
  const AuthFailure(this.type, [this.cause]);

  final AuthFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      AuthFailureType.configuration =>
        'Не настроены LOGTO_ENDPOINT, LOGTO_APP_ID или LOGTO_API_RESOURCE.',
      AuthFailureType.signIn =>
        'Не удалось войти через Logto. Попробуйте ещё раз.',
      AuthFailureType.session => 'Не удалось восстановить сеанс входа.',
      AuthFailureType.profile =>
        'Не удалось загрузить профиль. Попробуйте ещё раз.',
      AuthFailureType.accessToken => 'Не удалось получить токен доступа.',
      AuthFailureType.refreshToken => 'Не удалось обновить токен доступа.',
      AuthFailureType.tokenStorage => 'Не удалось прочитать данные входа.',
    },
  );
}
