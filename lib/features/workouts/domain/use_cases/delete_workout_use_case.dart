import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class DeleteWorkoutUseCase {
  const DeleteWorkoutUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<DeleteWorkoutFailure, Unit>> execute({
    required String workoutId,
  }) => _repository.delete(workoutId: workoutId);
}
