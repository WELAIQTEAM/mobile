import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/cancel_workout_exercise_selection_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class CancelWorkoutExerciseSelectionUseCase {
  const CancelWorkoutExerciseSelectionUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<CancelWorkoutExerciseSelectionFailure, Unit>> execute({
    required String workoutId,
    required String executionId,
  }) => _repository.cancelExerciseSelection(
    workoutId: workoutId,
    executionId: executionId,
  );
}
