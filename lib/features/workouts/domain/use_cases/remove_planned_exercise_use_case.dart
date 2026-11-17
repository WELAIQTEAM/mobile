import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/remove_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class RemovePlannedExerciseUseCase {
  const RemovePlannedExerciseUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<RemovePlannedExerciseFailure, Unit>> execute({
    required String workoutId,
    required String plannedExerciseId,
  }) => _repository.removePlannedExercise(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
  );
}
