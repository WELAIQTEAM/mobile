import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/add_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class AddPlannedExerciseUseCase {
  const AddPlannedExerciseUseCase(this._repository);
  final WorkoutRepository _repository;

  Future<Either<AddPlannedExerciseFailure, String>> execute({
    required String workoutId,
    required String exerciseId,
  }) async => (await _repository.addPlannedExercise(
    workoutId: workoutId,
    exerciseId: exerciseId,
  )).leftMap(AddPlannedExerciseFailure.unknown);
}
