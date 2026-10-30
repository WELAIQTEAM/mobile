import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_metadata_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class UpdateWorkoutMetadataUseCase {
  const UpdateWorkoutMetadataUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<UpdateWorkoutMetadataFailure, Workout>> execute({
    required String workoutId,
    required String title,
    required DateTime scheduledDate,
    String? notes,
  }) => _repository.updateMetadata(
    workoutId: workoutId,
    title: title,
    scheduledDate: scheduledDate,
    notes: notes,
  );
}
