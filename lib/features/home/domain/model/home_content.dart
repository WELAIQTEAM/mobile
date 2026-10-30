import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class HomeContent {
  const HomeContent({
    required this.userName,
    required this.workouts,
    required this.upcomingWorkouts,
    required this.lastWorkout,
    this.upcomingPlan,
    this.firstExercise,
  });

  final String userName;
  final List<WorkoutSummary> workouts;
  final List<WorkoutSummary> upcomingWorkouts;
  WorkoutSummary? get nextWorkout =>
      upcomingWorkouts.isEmpty ? null : upcomingWorkouts.first;
  final WorkoutSummary? lastWorkout;
  final Workout? upcomingPlan;
  final Exercise? firstExercise;
}
