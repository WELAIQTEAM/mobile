import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class CreateWorkoutUseCase {
  const CreateWorkoutUseCase(this._workouts);

  final WorkoutRepository _workouts;

  Future<Either<HomeFailure, Workout>> execute() => _workouts
      .create(title: 'Новая тренировка', scheduledDate: DateTime.now())
      .mapFailure((error) => HomeFailure(HomeFailureType.createWorkout, error));
}
