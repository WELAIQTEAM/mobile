class RestDurationInitialParams {
  const RestDurationInitialParams({this.exerciseName = '', this.initialDuration = Duration.zero});

  final String exerciseName;
  final Duration initialDuration;

  static RestDurationInitialParams fromRouteExtra(Object? extra) =>
      extra is RestDurationInitialParams ? extra : const RestDurationInitialParams();
}
