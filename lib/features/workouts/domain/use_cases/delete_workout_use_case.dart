import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class DeleteWorkoutUseCase {
  const DeleteWorkoutUseCase(this._repository, [this._onDeleted]);
  final void Function(String)? _onDeleted;

  final WorkoutRepository _repository;

  Future<Either<DeleteWorkoutFailure, Unit>> execute({
    required String workoutId,
  }) async {
    final result = await _repository.delete(workoutId: workoutId);
    if (result.isRight()) _onDeleted?.call(workoutId);
    return result;
  }
}
