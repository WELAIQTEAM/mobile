import 'package:fitai/core/watch_sync/watch_sync.g.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class WorkoutWatchMapper {
  const WorkoutWatchMapper._();

  static WatchWorkout map(Workout workout) => WatchWorkout(
    id: workout.id,
    title: workout.title,
    status: workout.status,
    scheduledDate: workout.scheduledDate?.toIso8601String(),
    startedAt: workout.startedAt?.toIso8601String(),
    finishedAt: workout.finishedAt?.toIso8601String(),
    notes: workout.notes,
    plan: workout.plan.map(_exercise).toList(),
    executions: workout.executions.map(_execution).toList(),
  );

  static WatchPlannedExercise _exercise(PlannedExercise exercise) => WatchPlannedExercise(
    id: exercise.id,
    exerciseId: exercise.exerciseId,
    position: exercise.position,
    notes: exercise.notes,
    sets: exercise.sets.map(_set).toList(),
  );

  static WatchPlannedSet _set(PlannedSet set) => WatchPlannedSet(
    id: set.id,
    position: set.position,
    kind: set.kind,
    minReps: set.minReps,
    maxReps: set.maxReps,
    targetWeightKg: set.targetWeightKg?.toDouble(),
    targetDurationSec: set.targetDurationSec,
    targetDistanceM: set.targetDistanceM?.toDouble(),
  );

  static WatchWorkoutExerciseExecution _execution(WorkoutExerciseExecution execution) => WatchWorkoutExerciseExecution(
    id: execution.id,
    plannedExerciseId: execution.plannedExerciseId,
    actualExerciseId: execution.actualExerciseId,
    outcome: execution.outcome,
    position: execution.position,
    notes: execution.notes,
    sets: execution.sets.map(_setExecution).toList(),
  );

  static WatchWorkoutSetExecution _setExecution(WorkoutSetExecution set) => WatchWorkoutSetExecution(
    id: set.id,
    plannedSetId: set.plannedSetId,
    outcome: switch (set.outcome) {
      WorkoutSetOutcome.performed => WatchWorkoutSetOutcome.performed,
      WorkoutSetOutcome.skipped => WatchWorkoutSetOutcome.skipped,
    },
    kind: set.kind,
    position: set.position,
    repetitions: set.repetitions,
    weightKg: set.weightKg?.toDouble(),
    durationSec: set.durationSec,
    distanceM: set.distanceM?.toDouble(),
    startedAtMs: set.startedAtMs,
    finishedAtMs: set.finishedAtMs,
  );
}
