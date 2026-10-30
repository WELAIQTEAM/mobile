import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutInitialParams {
  WorkoutInitialParams({
    this.workoutId = '',
    this.workoutTitle = 'Верх тела A',
    List<WorkoutExercise> exercises = const [],
  }) : exercises = List.unmodifiable(exercises);

  final String workoutId;
  final String workoutTitle;
  final List<WorkoutExercise> exercises;

  static WorkoutInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutInitialParams ? extra : WorkoutInitialParams();
}
