import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class ReorderWorkoutExercisesUseCase {
  const ReorderWorkoutExercisesUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<ReorderWorkoutExercisesFailure, Workout>> execute({required String workoutId, required List<String> plannedExerciseIds}) =>
      _repository.reorderExercises(workoutId: workoutId, plannedExerciseIds: plannedExerciseIds);
}
