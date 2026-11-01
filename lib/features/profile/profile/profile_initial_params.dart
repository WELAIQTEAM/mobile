class ProfileInitialParams {
  const ProfileInitialParams();

  static ProfileInitialParams fromRouteExtra(Object? extra) =>
      extra is ProfileInitialParams ? extra : const ProfileInitialParams();
}
