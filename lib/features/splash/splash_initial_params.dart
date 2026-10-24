class SplashInitialParams {
  const SplashInitialParams({this.appName = 'FitAI'});

  final String appName;

  static SplashInitialParams fromRouteExtra(Object? extra) =>
      extra is SplashInitialParams ? extra : const SplashInitialParams();
}
