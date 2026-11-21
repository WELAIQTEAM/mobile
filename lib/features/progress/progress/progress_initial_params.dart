class ProgressInitialParams {
  const ProgressInitialParams();

  static ProgressInitialParams fromRouteExtra(Object? extra) =>
      extra is ProgressInitialParams ? extra : const ProgressInitialParams();
}
