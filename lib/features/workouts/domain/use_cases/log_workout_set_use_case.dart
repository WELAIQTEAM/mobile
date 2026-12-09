import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LogWorkoutSetUseCase {
  const LogWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<LogWorkoutSetFailure, WorkoutSetExecution>> execute({
    required Workout? workout,
    required List<WorkoutExercise> exercises,
    required WorkoutSetInputTarget target,
    required Map<String, ({int? weight, int? repetitions})> plannedInputs,
    required Map<String, List<({int id, int weight, int repetitions})>> extraInputs,
    required int currentExerciseIndex,
    required int currentSetIndex,
    required int currentWeightKg,
    required int currentRepetitions,
    num? recalledWeight,
    int? recalledDuration,
    num? recalledDistance,
    required int elapsedSeconds,
    required bool isCurrentSetRunning,
  }) async {
    if (workout == null || workout.status == 'finished') {
      return left(const LogWorkoutSetFailure.unknown(ApiError(type: ApiErrorType.unknown)));
    }
    Future<Either<LogWorkoutSetFailure, WorkoutSetExecution>> record({
      required String exerciseId,
      String? plannedSetId,
      required String kind,
      required int repetitions,
      required num weightKg,
      int? durationSec,
      num? distanceM,
      int? startedAtMs,
      int? finishedAtMs,
    }) async {
      final result = await _repository.recordSet(
        workoutId: workout.id,
        plannedExerciseId: exerciseId,
        plannedSetId: plannedSetId,
        outcome: WorkoutSetOutcome.performed,
        kind: kind,
        repetitions: repetitions,
        weightKg: weightKg,
        durationSec: durationSec,
        distanceM: distanceM,
        startedAtMs: startedAtMs,
        finishedAtMs: finishedAtMs,
      );
      return result
          .leftMap(LogWorkoutSetFailure.unknown)
          .map(
            (id) => WorkoutSetExecution(
              id: id,
              plannedSetId: plannedSetId,
              outcome: WorkoutSetOutcome.performed,
              kind: kind,
              repetitions: repetitions,
              weightKg: weightKg,
              durationSec: durationSec,
              distanceM: distanceM,
              startedAtMs: startedAtMs,
              finishedAtMs: finishedAtMs,
            ),
          );
    }

    switch (target) {
      case PlannedWorkoutSetInputTarget():
        final exerciseIndex = exercises.indexWhere((item) => item.planned.id == target.exerciseId);
        if (exerciseIndex < 0) return left(const LogWorkoutSetFailure.unknown(ApiError(type: ApiErrorType.unknown)));
        final sets = exercises[exerciseIndex].planned.sessionSets;
        final setIndex = sets.indexWhere((set) => set.id == target.setId);
        if (setIndex < 0 ||
            workout.executions.any(
              (execution) =>
                  execution.plannedExerciseId == target.exerciseId &&
                  execution.sets.any((set) => set.plannedSetId == target.setId),
            )) {
          return left(const LogWorkoutSetFailure.unknown(ApiError(type: ApiErrorType.unknown)));
        }
        final set = sets[setIndex];
        final input = plannedInputs[set.id];
        final current = exerciseIndex == currentExerciseIndex && setIndex == currentSetIndex;
        final now = DateTime.now().millisecondsSinceEpoch;
        return record(
          exerciseId: target.exerciseId,
          plannedSetId: set.id,
          kind: set.kind,
          repetitions: input?.repetitions ?? (current ? currentRepetitions : set.minReps ?? 0),
          durationSec: recalledDuration,
          distanceM: recalledDistance,
          weightKg: recalledWeight ?? input?.weight ?? (current ? currentWeightKg : set.targetWeightKg?.round() ?? 0),
          startedAtMs: current && isCurrentSetRunning ? now - elapsedSeconds * 1000 : null,
          finishedAtMs: current && isCurrentSetRunning ? now : null,
        );
      case ExtraWorkoutSetInputTarget():
        final input = extraInputs[target.exerciseId]?.where((item) => item.id == target.setId).firstOrNull;
        if (input == null) return left(const LogWorkoutSetFailure.unknown(ApiError(type: ApiErrorType.unknown)));
        return record(
          exerciseId: target.exerciseId,
          kind: 'working',
          repetitions: input.repetitions,
          weightKg: input.weight,
        );
    }
  }
}
