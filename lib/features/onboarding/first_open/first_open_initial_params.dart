class FirstOpenInitialParams {
  const FirstOpenInitialParams();

  static FirstOpenInitialParams fromRouteExtra(Object? extra) =>
      extra is FirstOpenInitialParams ? extra : const FirstOpenInitialParams();
}
