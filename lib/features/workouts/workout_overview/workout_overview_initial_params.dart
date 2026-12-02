import 'package:fitai/features/workouts/domain/model/workout.dart';

class WorkoutOverviewInitialParams {
  const WorkoutOverviewInitialParams({this.workoutId = ''}) : workout = null;

  WorkoutOverviewInitialParams.fromWorkout(Workout value) : workoutId = value.id, workout = value;

  final Workout? workout;

  final String workoutId;

  static WorkoutOverviewInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutOverviewInitialParams ? extra : const WorkoutOverviewInitialParams();
}
