import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_skipped_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class CorrectSkippedWorkoutExerciseUseCase {
  const CorrectSkippedWorkoutExerciseUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<CorrectSkippedWorkoutExerciseFailure, Workout>> execute({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    required List<SetExecutionInput> sets,
    String? notes,
  }) => _repository.correctSkippedExercise(
    workoutId: workoutId,
    executionId: executionId,
    actualExerciseId: actualExerciseId,
    sets: sets,
    notes: notes,
  );
}
