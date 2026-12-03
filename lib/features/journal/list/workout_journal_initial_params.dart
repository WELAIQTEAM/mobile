class WorkoutJournalInitialParams {
  const WorkoutJournalInitialParams({this.date});
  final DateTime? date;

  static WorkoutJournalInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalInitialParams ? extra : const WorkoutJournalInitialParams();
}
