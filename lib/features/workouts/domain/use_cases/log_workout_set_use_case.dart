import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LogWorkoutSetUseCase {
  const LogWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<LogWorkoutSetFailure, WorkoutSetExecution>> execute({
    required Workout? workout,
    required WorkoutSetInputTarget target,
    required WorkoutSetDraft? draft,
    int? elapsedSeconds,
  }) async {
    if (workout == null || workout.status != 'in_progress') return left(const LogWorkoutSetFailure.unavailable());
    final row = workout.plan.where((item) => item.id == target.exerciseId).firstOrNull;
    if (row == null || target.isRecordedIn(workout.executions)) {
      return left(const LogWorkoutSetFailure.unavailable());
    }

    PlannedSet? planned;
    switch (target) {
      case PlannedWorkoutSetInputTarget():
        planned = row.sessionSets.where((set) => set.id == target.setId).firstOrNull;
        if (planned == null) return left(const LogWorkoutSetFailure.unavailable());
      case ExtraWorkoutSetInputTarget():
        if (draft == null) return left(const LogWorkoutSetFailure.unavailable());
    }

    final execution = workout.executions.where((item) => item.plannedExerciseId == target.exerciseId).firstOrNull;
    final actualId = execution?.actualExerciseId ?? row.exerciseId;
    final exercise = workout.exercises.where((item) => item.id == actualId).firstOrNull;
    if (exercise == null) return left(const LogWorkoutSetFailure.unavailable());
    final values = (draft ?? const WorkoutSetDraft())
        .withDefaults(weightKg: planned?.targetWeightKg, repetitions: planned?.reps)
        .forMeasurement(exercise.measurementType);
    if (values == null) return left(const LogWorkoutSetFailure.invalidMeasurements());

    final kind = planned?.kind ?? 'working';
    int? start;
    int? end;
    if (planned != null && elapsedSeconds != null && elapsedSeconds >= 0) {
      end = DateTime.now().millisecondsSinceEpoch;
      start = end - elapsedSeconds * 1000;
    }
    final result = await _repository.recordSet(
      workoutId: workout.id,
      plannedExerciseId: row.id,
      plannedSetId: planned?.id,
      outcome: WorkoutSetOutcome.performed,
      kind: kind,
      repetitions: values.repetitions,
      weightKg: values.weightKg,
      durationSec: values.durationSec,
      distanceM: values.distanceM,
      startedAtMs: start,
      finishedAtMs: end,
    );
    return result.map(
      (id) => WorkoutSetExecution(
        id: id,
        plannedSetId: planned?.id,
        outcome: WorkoutSetOutcome.performed,
        kind: kind,
        repetitions: values.repetitions,
        weightKg: values.weightKg,
        durationSec: values.durationSec,
        distanceM: values.distanceM,
        startedAtMs: start,
        finishedAtMs: end,
      ),
    );
  }
}
