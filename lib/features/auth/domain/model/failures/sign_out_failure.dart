enum SignOutFailureType { unknown, browserCancelled, browserFailed }

class SignOutFailure {
  const SignOutFailure([this.cause]) : type = SignOutFailureType.unknown;
  const SignOutFailure.browserCancelled(this.cause) : type = SignOutFailureType.browserCancelled;
  const SignOutFailure.browserFailed(this.cause) : type = SignOutFailureType.browserFailed;

  final SignOutFailureType type;
  final Object? cause;

  bool get localSessionEnded => type != SignOutFailureType.unknown;
}
