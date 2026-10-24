class OnboardingInitialParams {
  const OnboardingInitialParams({this.subject});

  final String? subject;

  static OnboardingInitialParams fromRouteExtra(Object? extra) =>
      extra is OnboardingInitialParams
      ? extra
      : const OnboardingInitialParams();
}
