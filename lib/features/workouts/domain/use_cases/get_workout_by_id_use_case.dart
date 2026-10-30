import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class GetWorkoutByIdUseCase {
  const GetWorkoutByIdUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<GetWorkoutByIdFailure, Workout>> execute(String id) =>
      _repository.getById(id).mapFailure(GetWorkoutByIdFailure.unknown);
}
