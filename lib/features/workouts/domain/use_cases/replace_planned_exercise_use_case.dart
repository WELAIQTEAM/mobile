import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class ReplacePlannedExerciseUseCase {
  const ReplacePlannedExerciseUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<ReplacePlannedExerciseFailure, Workout>> execute({
    required String workoutId,
    required String plannedExerciseId,
    required String exerciseId,
    bool useInFutureWorkouts = false,
  }) => _repository.replacePlannedExercise(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
    exerciseId: exerciseId,
    useInFutureWorkouts: useInFutureWorkouts,
  );
}
