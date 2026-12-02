import 'package:fitai/features/workouts/domain/model/workout.dart';

enum JournalDetailsMode { history, review, share }

class WorkoutJournalDetailsInitialParams {
  const WorkoutJournalDetailsInitialParams({this.workoutId = '', this.mode = JournalDetailsMode.history})
    : workout = null;

  WorkoutJournalDetailsInitialParams.fromWorkout(Workout value, {this.mode = JournalDetailsMode.history})
    : workout = value,
      workoutId = value.id;

  final Workout? workout;

  final String workoutId;
  final JournalDetailsMode mode;

  static WorkoutJournalDetailsInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalDetailsInitialParams ? extra : const WorkoutJournalDetailsInitialParams();
}
