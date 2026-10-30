import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_workout_plan_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class ReplaceWorkoutPlanUseCase {
  const ReplaceWorkoutPlanUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<ReplaceWorkoutPlanFailure, Workout>> execute({
    required String workoutId,
    required List<PlannedExerciseInput> exercises,
  }) => _repository.replacePlan(workoutId: workoutId, exercises: exercises);
}
