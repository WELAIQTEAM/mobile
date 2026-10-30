import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class FinishWorkoutUseCase {
  const FinishWorkoutUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<FinishWorkoutFailure, Workout>> execute({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  }) => _repository
      .finish(
        workoutId: workoutId,
        skippedPlannedExerciseIds: skippedPlannedExerciseIds,
        skippedPlannedSetIds: skippedPlannedSetIds,
      )
      .mapFailure(FinishWorkoutFailure.unknown);
}
