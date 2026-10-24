class AuthEntryInitialParams {
  const AuthEntryInitialParams();

  static AuthEntryInitialParams fromRouteExtra(Object? extra) =>
      extra is AuthEntryInitialParams ? extra : const AuthEntryInitialParams();
}
