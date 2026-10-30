import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class ResolveWorkoutProgressUseCase {
  const ResolveWorkoutProgressUseCase();

  WorkoutProgress execute({
    required List<WorkoutExercise> exercises,
    required Workout? workout,
    required int exerciseIndex,
    required int setIndex,
  }) {
    WorkoutExerciseExecution? executionFor(String id) {
      for (final execution
          in workout?.executions ?? <WorkoutExerciseExecution>[]) {
        if (execution.plannedExerciseId == id) return execution;
      }
      return null;
    }

    WorkoutSetExecution? recordedSet(
      WorkoutExerciseExecution? execution,
      String id,
    ) {
      for (final set in execution?.sets.reversed ?? <WorkoutSetExecution>[]) {
        if (set.plannedSetId == id) return set;
      }
      return null;
    }

    WorkoutResumeProgress? resume;
    for (var i = 0; i < exercises.length && resume == null; i++) {
      final exercise = exercises[i].planned;
      final execution = executionFor(exercise.id);
      if (execution?.outcome == 'skipped') continue;
      final sets = exercise.workingSets;
      for (var j = 0; j < sets.length; j++) {
        final set = sets[j];
        if (recordedSet(execution, set.id) != null) continue;
        WorkoutSetExecution? previous;
        for (var k = j - 1; k >= 0; k--) {
          final candidate = recordedSet(execution, sets[k].id);
          if (candidate?.outcome == WorkoutSetOutcome.performed) {
            previous = candidate;
            break;
          }
        }
        resume = WorkoutResumeProgress(
          exerciseIndex: i,
          setIndex: j,
          weightKg:
              previous?.weightKg?.round() ?? set.targetWeightKg?.round() ?? 80,
          repetitions: previous?.repetitions ?? set.minReps ?? 7,
        );
        break;
      }
    }

    final exercise = exercises.isEmpty
        ? null
        : exercises[exerciseIndex].planned;
    final sets = exercise?.workingSets ?? <PlannedSet>[];
    final set = sets.isEmpty ? null : sets[setIndex.clamp(0, sets.length - 1)];
    final execution = exercise == null ? null : executionFor(exercise.id);
    final recordedIds = {
      for (final execution
          in workout?.executions ?? <WorkoutExerciseExecution>[])
        for (final set in execution.sets) set.plannedSetId,
    };
    return WorkoutProgress(
      exercise: exercise,
      set: set,
      execution: execution,
      recordedSet: set == null ? null : recordedSet(execution, set.id),
      unrecordedSetIds: [
        for (final exercise in workout?.plan ?? [])
          for (final set in exercise.workingSets)
            if (!recordedIds.contains(set.id)) set.id,
      ],
      resume: resume,
    );
  }
}
