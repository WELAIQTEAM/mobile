import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutReplaceExerciseInitialParams {
  const WorkoutReplaceExerciseInitialParams({this.workoutId = '', this.exercise});

  final String workoutId;
  final WorkoutExercise? exercise;

  static WorkoutReplaceExerciseInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutReplaceExerciseInitialParams ? extra : const WorkoutReplaceExerciseInitialParams();
}
