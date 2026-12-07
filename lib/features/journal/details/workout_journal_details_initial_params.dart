import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

enum JournalDetailsMode { history, review, share }

class WorkoutJournalDetailsInitialParams {
  const WorkoutJournalDetailsInitialParams({this.workoutId = '', this.mode = JournalDetailsMode.history})
    : workout = null,
      history = null;

  WorkoutJournalDetailsInitialParams.fromHistory(WorkoutHistory value)
    : workoutId = value.id,
      history = value,
      workout = null,
      mode = JournalDetailsMode.history;

  WorkoutJournalDetailsInitialParams.fromWorkout(Workout value, {this.mode = JournalDetailsMode.history})
    : history = null,
      workout = value,
      workoutId = value.id;

  final WorkoutHistory? history;
  final Workout? workout;

  final String workoutId;
  final JournalDetailsMode mode;

  static WorkoutJournalDetailsInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalDetailsInitialParams ? extra : const WorkoutJournalDetailsInitialParams();
}
