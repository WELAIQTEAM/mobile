import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';

class WorkoutExercise {
  const WorkoutExercise(this.planned, this.exercise);

  final PlannedExercise planned;
  final Exercise exercise;
}

class WorkoutOverviewContent {
  const WorkoutOverviewContent({
    required this.workout,
    required this.exercises,
  });

  final Workout workout;
  final List<WorkoutExercise> exercises;
}
