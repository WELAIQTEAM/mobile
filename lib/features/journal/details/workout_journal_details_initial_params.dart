enum JournalDetailsMode { history, review, share }

class WorkoutJournalDetailsInitialParams {
  const WorkoutJournalDetailsInitialParams({this.workoutId = '', this.mode = JournalDetailsMode.history});

  final String workoutId;
  final JournalDetailsMode mode;

  static WorkoutJournalDetailsInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalDetailsInitialParams ? extra : const WorkoutJournalDetailsInitialParams();
}
