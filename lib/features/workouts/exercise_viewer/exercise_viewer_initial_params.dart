import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';

class ExerciseViewerInitialParams {
  const ExerciseViewerInitialParams({this.item, this.group, this.setIndex = 0, this.allowDelete = false});
  final WorkoutExercise? item;
  final WorkoutExerciseGroup? group;
  final bool allowDelete;
  final int setIndex;
  static ExerciseViewerInitialParams fromRouteExtra(Object? extra) =>
      extra is ExerciseViewerInitialParams ? extra : const ExerciseViewerInitialParams();
}
