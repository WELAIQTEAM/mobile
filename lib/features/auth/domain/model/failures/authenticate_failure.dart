enum AuthenticateFailureType { configuration, unknown }

class AuthenticateFailure {
  const AuthenticateFailure.configuration() : type = AuthenticateFailureType.configuration;
  const AuthenticateFailure.unknown() : type = AuthenticateFailureType.unknown;
  final AuthenticateFailureType type;
}
