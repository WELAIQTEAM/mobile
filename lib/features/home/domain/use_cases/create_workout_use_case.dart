import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/failures/create_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class CreateWorkoutUseCase {
  const CreateWorkoutUseCase(this._workouts);

  final WorkoutRepository _workouts;

  Future<Either<CreateWorkoutFailure, Workout>> execute(String programId) => _workouts
      .create(programId: programId, title: 'Новая тренировка', scheduledDate: DateTime.now())
      .mapFailure(CreateWorkoutFailure.unknown);
}
