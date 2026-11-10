import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/record_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class RecordWorkoutSetUseCase {
  const RecordWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<RecordWorkoutSetFailure, String>> execute({
    required String workoutId,
    required String plannedExerciseId,
    String? actualExerciseId,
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
      .recordSet(
        workoutId: workoutId,
        plannedExerciseId: plannedExerciseId,
        actualExerciseId: actualExerciseId,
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
      .mapFailure(RecordWorkoutSetFailure.unknown);
}
