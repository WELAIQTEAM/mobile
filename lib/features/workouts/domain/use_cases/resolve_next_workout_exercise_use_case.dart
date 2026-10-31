import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';

class ResolveNextWorkoutExerciseUseCase {
  const ResolveNextWorkoutExerciseUseCase();

  WorkoutResumeProgress? execute({
    required List<WorkoutExercise> exercises,
    required int currentExerciseIndex,
  }) {
    final nextIndex = currentExerciseIndex + 1;
    if (nextIndex >= exercises.length) return null;
    final sets = exercises[nextIndex].planned.workingSets;
    final set = sets.isEmpty ? null : sets.first;
    return WorkoutResumeProgress(
      exerciseIndex: nextIndex,
      setIndex: 0,
      weightKg: set?.targetWeightKg?.round() ?? 80,
      repetitions: set?.minReps ?? 7,
    );
  }
}
