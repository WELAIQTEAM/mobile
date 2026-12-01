import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class WorkoutInitialParams {
  WorkoutInitialParams({
    this.workoutId = '',
    this.workoutTitle = 'Верх тела A',
    List<WorkoutExercise> exercises = const [],
  }) : prefetchedWorkout = null,
       exercises = List.unmodifiable(exercises);

  WorkoutInitialParams.fromWorkout(Workout workout, {List<WorkoutExercise> exercises = const []})
    : workoutId = workout.id,
      workoutTitle = workout.title,
      exercises = List.unmodifiable(exercises),
      prefetchedWorkout = workout;

  final Workout? prefetchedWorkout;
  final String workoutId;
  final String workoutTitle;
  final List<WorkoutExercise> exercises;

  static WorkoutInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutInitialParams ? extra : WorkoutInitialParams();
}
