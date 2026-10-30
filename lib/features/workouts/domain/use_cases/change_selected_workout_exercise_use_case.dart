import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/change_selected_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class ChangeSelectedWorkoutExerciseUseCase {
  const ChangeSelectedWorkoutExerciseUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<ChangeSelectedWorkoutExerciseFailure, String>> execute({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    String? notes,
  }) => _repository.changeSelectedExercise(
    workoutId: workoutId,
    executionId: executionId,
    actualExerciseId: actualExerciseId,
    notes: notes,
  );
}
