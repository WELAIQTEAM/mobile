import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class ListWorkoutsUseCase {
  const ListWorkoutsUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<ListWorkoutsFailure, List<WorkoutSummary>>> execute({
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  }) => _repository
      .list(
        status: status,
        scheduledFrom: scheduledFrom,
        scheduledTo: scheduledTo,
        limit: limit,
        offset: offset,
      )
      .mapFailure(ListWorkoutsFailure.unknown);
}
