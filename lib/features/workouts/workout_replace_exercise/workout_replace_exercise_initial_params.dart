import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutReplaceExerciseInitialParams {
  const WorkoutReplaceExerciseInitialParams({this.workoutId = '', this.exercise, this.groupLabel, this.template});

  final WorkoutTemplate? template;
  final String workoutId;
  final String? groupLabel;
  final WorkoutExercise? exercise;

  static WorkoutReplaceExerciseInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutReplaceExerciseInitialParams ? extra : const WorkoutReplaceExerciseInitialParams();
}
