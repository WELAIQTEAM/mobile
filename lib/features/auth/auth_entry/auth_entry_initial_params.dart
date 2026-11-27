enum AuthEntryAction { register, signIn }

class AuthEntryInitialParams {
  const AuthEntryInitialParams({this.action});

  final AuthEntryAction? action;

  static AuthEntryInitialParams fromRouteExtra(Object? extra) =>
      extra is AuthEntryInitialParams ? extra : const AuthEntryInitialParams();
}
