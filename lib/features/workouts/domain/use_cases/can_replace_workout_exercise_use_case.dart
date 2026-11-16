import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class CanReplaceWorkoutExerciseUseCase {
  const CanReplaceWorkoutExerciseUseCase();

  bool execute({required Workout? workout, required WorkoutExercise exercise}) {
    if (workout == null || workout.status != 'in_progress') return false;
    final execution = workout.executions.where((entry) => entry.plannedExerciseId == exercise.planned.id).firstOrNull;
    return execution == null || (execution.outcome == 'pending' && execution.sets.isEmpty);
  }
}
