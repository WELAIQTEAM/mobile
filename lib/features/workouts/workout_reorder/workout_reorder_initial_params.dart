import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutReorderInitialParams {
  const WorkoutReorderInitialParams({this.workoutId = '', this.workoutTitle = '', this.exercises = const []});

  final String workoutId;
  final String workoutTitle;
  final List<WorkoutExercise> exercises;

  static WorkoutReorderInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutReorderInitialParams ? extra : const WorkoutReorderInitialParams();
}
