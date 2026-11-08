import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class UpdateWorkoutSetUseCase {
  const UpdateWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<UpdateWorkoutSetFailure, String>> execute({
    required String workoutId,
    required String setId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
    int? startedAtMs,
    int? finishedAtMs,
  }) => _repository
      .updateSet(
        workoutId: workoutId,
        setId: setId,
        outcome: outcome,
        plannedSetId: plannedSetId,
        kind: kind,
        repetitions: repetitions,
        weightKg: weightKg,
        durationSec: durationSec,
        distanceM: distanceM,
        startedAtMs: startedAtMs,
        finishedAtMs: finishedAtMs,
      )
      .mapFailure(UpdateWorkoutSetFailure.unknown);
}
