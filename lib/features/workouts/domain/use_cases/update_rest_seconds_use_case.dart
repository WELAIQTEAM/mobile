import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_rest_seconds_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class UpdateRestSecondsUseCase {
  const UpdateRestSecondsUseCase(this._repository);
  final WorkoutRepository _repository;

  Future<Either<UpdateRestSecondsFailure, Workout>> execute({
    required String workoutId,
    required String plannedExerciseId,
    required int restSeconds,
  }) => _repository.updateRestSeconds(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
    restSeconds: restSeconds,
  );
}
