import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/domain/model/failures/create_workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class CreateWorkoutUseCase {
  const CreateWorkoutUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<CreateWorkoutFailure, Workout>> execute({
    required String programId,
    required String title,
    DateTime? scheduledDate,
    bool startNow = false,
    List<PlannedExerciseInput>? exercises,
  }) => _repository
      .create(
        programId: programId,
        title: title,
        scheduledDate: scheduledDate,
        startNow: startNow,
        exercises: exercises,
      )
      .mapFailure(CreateWorkoutFailure.unknown);
}
