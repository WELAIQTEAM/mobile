import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/skip_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class SkipWorkoutExerciseUseCase {
  const SkipWorkoutExerciseUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<SkipWorkoutExerciseFailure, String>> execute({
    required String workoutId,
    required String plannedExerciseId,
  }) => _repository.skipExercise(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
  );
}
