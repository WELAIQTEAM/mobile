class AllWorkoutsInitialParams {
  const AllWorkoutsInitialParams({this.date});
  final DateTime? date;
  static AllWorkoutsInitialParams fromRouteExtra(Object? extra) =>
      extra is AllWorkoutsInitialParams ? extra : const AllWorkoutsInitialParams();
}
