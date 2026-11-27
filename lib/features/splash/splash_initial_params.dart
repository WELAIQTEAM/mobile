class SplashInitialParams {
  const SplashInitialParams();

  static SplashInitialParams fromRouteExtra(Object? extra) =>
      extra is SplashInitialParams ? extra : const SplashInitialParams();
}
