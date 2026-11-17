class WorkoutJournalInitialParams {
  const WorkoutJournalInitialParams();

  static WorkoutJournalInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalInitialParams ? extra : const WorkoutJournalInitialParams();
}
