import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LoadWorkoutOverviewUseCase {
  const LoadWorkoutOverviewUseCase(this._workouts, this._exercises);

  final WorkoutRepository _workouts;
  final ExerciseRepository _exercises;

  Future<Either<WorkoutFailure, WorkoutOverviewContent>> execute(
    String workoutId,
  ) async {
    if (workoutId.isEmpty) {
      return failure(const WorkoutFailure(WorkoutFailureType.missingWorkoutId));
    }
    final workoutResult = await _workouts.getById(workoutId);
    final workoutFailure = workoutResult.getFailure();
    if (workoutFailure != null) return failure(workoutFailure);
    final workout = workoutResult.getSuccess()!;
    final planned = [...workout.plan]
      ..sort((a, b) => a.position.compareTo(b.position));
    final exercises = <WorkoutExercise>[];
    for (final item in planned) {
      final exerciseResult = await _exercises.getById(item.exerciseId);
      final exerciseFailure = exerciseResult.getFailure();
      if (exerciseFailure != null) {
        return failure(
          WorkoutFailure(WorkoutFailureType.loadExercises, exerciseFailure),
        );
      }
      exercises.add(WorkoutExercise(item, exerciseResult.getSuccess()!));
    }
    return success(
      WorkoutOverviewContent(
        workout: workout,
        exercises: List.unmodifiable(exercises),
      ),
    );
  }
}
