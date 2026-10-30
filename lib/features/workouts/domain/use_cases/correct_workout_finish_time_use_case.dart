import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_workout_finish_time_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class CorrectWorkoutFinishTimeUseCase {
  const CorrectWorkoutFinishTimeUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<CorrectWorkoutFinishTimeFailure, Workout>> execute({
    required String workoutId,
    required int finishedAtMs,
  }) => _repository.correctFinishTime(
    workoutId: workoutId,
    finishedAtMs: finishedAtMs,
  );
}
