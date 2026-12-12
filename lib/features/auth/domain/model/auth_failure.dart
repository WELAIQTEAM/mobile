import 'package:fitai/core/domain/model/api_error.dart';

enum AuthFailureType { configuration, signIn, session, programs, accessToken }

class AuthFailure {
  const AuthFailure(this.type, [this.cause]);

  final AuthFailureType type;
  final ApiError? cause;
}
