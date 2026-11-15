import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutReplaceExerciseInitialParams {
  const WorkoutReplaceExerciseInitialParams({this.workoutId = '', this.exercise, this.execution});

  final String workoutId;
  final WorkoutExercise? exercise;
  final WorkoutExerciseExecution? execution;

  static WorkoutReplaceExerciseInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutReplaceExerciseInitialParams ? extra : const WorkoutReplaceExerciseInitialParams();
}
