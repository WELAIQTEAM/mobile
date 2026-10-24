class HomeInitialParams {
  const HomeInitialParams();

  static HomeInitialParams fromRouteExtra(Object? extra) =>
      extra is HomeInitialParams ? extra : const HomeInitialParams();
}
