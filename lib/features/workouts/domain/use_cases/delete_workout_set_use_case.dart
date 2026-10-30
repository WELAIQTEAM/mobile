import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class DeleteWorkoutSetUseCase {
  const DeleteWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<DeleteWorkoutSetFailure, Unit>> execute({
    required String workoutId,
    required String setId,
  }) => _repository
      .deleteSet(workoutId: workoutId, setId: setId)
      .mapFailure(DeleteWorkoutSetFailure.unknown);
}
