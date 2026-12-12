enum SignOutFailureType { unknown, browserCancelled, browserFailed }

class SignOutFailure {
  const SignOutFailure() : type = SignOutFailureType.unknown;
  const SignOutFailure.browserCancelled() : type = SignOutFailureType.browserCancelled;
  const SignOutFailure.browserFailed() : type = SignOutFailureType.browserFailed;

  final SignOutFailureType type;

  bool get localSessionEnded => type != SignOutFailureType.unknown;
}
