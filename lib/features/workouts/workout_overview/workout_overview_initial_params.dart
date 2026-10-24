class WorkoutOverviewInitialParams {
  const WorkoutOverviewInitialParams({this.workoutId = ''});

  final String workoutId;

  static WorkoutOverviewInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutOverviewInitialParams
      ? extra
      : const WorkoutOverviewInitialParams();
}
