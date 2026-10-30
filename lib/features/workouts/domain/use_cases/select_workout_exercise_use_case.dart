import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/select_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class SelectWorkoutExerciseUseCase {
  const SelectWorkoutExerciseUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<SelectWorkoutExerciseFailure, String>> execute({
    required String workoutId,
    String? plannedExerciseId,
    required String actualExerciseId,
  }) => _repository
      .selectExercise(
        workoutId: workoutId,
        plannedExerciseId: plannedExerciseId,
        actualExerciseId: actualExerciseId,
      )
      .mapFailure(SelectWorkoutExerciseFailure.unknown);
}
