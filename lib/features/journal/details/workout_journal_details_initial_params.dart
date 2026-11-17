class WorkoutJournalDetailsInitialParams {
  const WorkoutJournalDetailsInitialParams({this.workoutId = ''});

  final String workoutId;

  static WorkoutJournalDetailsInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalDetailsInitialParams ? extra : const WorkoutJournalDetailsInitialParams();
}
