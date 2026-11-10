import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LogWorkoutSetUseCase {
  const LogWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<LogWorkoutSetFailure, String>> execute({
    required String workoutId,
    required PlannedExercise exercise,
    required PlannedSet set,
    required String? editingSetId,
    required int repetitions,
    required int weightKg,
    int? startedAtMs,
    int? finishedAtMs,
  }) async {
    final result = editingSetId == null
        ? await _repository.recordSet(
            workoutId: workoutId,
            plannedExerciseId: exercise.id,
            outcome: WorkoutSetOutcome.performed,
            plannedSetId: set.id,
            kind: set.kind,
            repetitions: repetitions,
            weightKg: weightKg,
            startedAtMs: startedAtMs,
            finishedAtMs: finishedAtMs,
          )
        : await _repository.updateSet(
            workoutId: workoutId,
            setId: editingSetId,
            outcome: WorkoutSetOutcome.performed,
            plannedSetId: set.id,
            kind: set.kind,
            repetitions: repetitions,
            weightKg: weightKg,
            startedAtMs: startedAtMs,
            finishedAtMs: finishedAtMs,
          );
    return result.leftMap(LogWorkoutSetFailure.new);
  }
}
