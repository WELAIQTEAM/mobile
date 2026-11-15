import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutReorderInitialParams {
  const WorkoutReorderInitialParams({this.workoutId = '', this.exercises = const []});

  final String workoutId;
  final List<WorkoutExercise> exercises;

  static WorkoutReorderInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutReorderInitialParams ? extra : const WorkoutReorderInitialParams();
}
