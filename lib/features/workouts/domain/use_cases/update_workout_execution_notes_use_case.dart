import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_execution_notes_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class UpdateWorkoutExecutionNotesUseCase {
  const UpdateWorkoutExecutionNotesUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<UpdateWorkoutExecutionNotesFailure, String>> execute({
    required String workoutId,
    required String executionId,
    required String? notes,
  }) => _repository.updateExecutionNotes(
    workoutId: workoutId,
    executionId: executionId,
    notes: notes,
  );
}
