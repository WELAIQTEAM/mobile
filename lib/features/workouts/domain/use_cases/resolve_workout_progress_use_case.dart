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
    // Resume follows plan order even when the first unfinished row belongs to a superset.
    WorkoutResumeProgress? resume;
    for (var i = 0; i < exercises.length && resume == null; i++) {
      resume = resumeExercise(exercises: exercises, workout: workout, exerciseIndex: i);
    }

    final exercise = exercises.elementAtOrNull(exerciseIndex)?.planned;
    final sets = exercise?.sessionSets ?? <PlannedSet>[];
    final set = sets.isEmpty ? null : sets[setIndex.clamp(0, sets.length - 1)];
    final execution = exercise == null ? null : _executionFor(workout, exercise.id);
    return WorkoutProgress(
      exercise: exercise,
      set: set,
      execution: execution,
      recordedSet: set == null ? null : _recordedSet(execution, set.id),
      resume: resume,
    );
  }

  WorkoutResumeProgress? resumeExercise({
    required List<WorkoutExercise> exercises,
    required Workout? workout,
    required int exerciseIndex,
    int? justRecordedSetIndex,
  }) {
    final exercise = exercises.elementAtOrNull(exerciseIndex)?.planned;
    if (exercise == null) return null;
    final execution = _executionFor(workout, exercise.id);
    if (execution?.outcome == 'skipped') return null;
    final sets = exercise.sessionSets;
    WorkoutSetExecution? previous;
    for (final (index, set) in sets.indexed) {
      final recorded = _recordedSet(execution, set.id);
      if (recorded?.outcome == WorkoutSetOutcome.performed) previous = recorded;
      if (recorded != null || index == justRecordedSetIndex) continue;
      return WorkoutResumeProgress(
        exerciseIndex: exerciseIndex,
        setIndex: index,
        weightKg: previous?.weightKg?.round() ?? set.targetWeightKg?.round() ?? 0,
        repetitions: previous?.repetitions ?? set.reps ?? 0,
      );
    }
    return null;
  }

  /// During a session, finish the earliest incomplete round before leaving the superset.
  WorkoutResumeProgress? nextSet({
    required List<WorkoutExercise> exercises,
    required Workout workout,
    required int exerciseIndex,
    required int? justRecordedSetIndex,
  }) {
    final current = exercises.elementAtOrNull(exerciseIndex)?.planned;
    if (current == null) return null;

    // The write may have succeeded before the refreshed workout arrives.
    WorkoutResumeProgress? remaining(int index) => resumeExercise(
      exercises: exercises,
      workout: workout,
      exerciseIndex: index,
      justRecordedSetIndex: index == exerciseIndex ? justRecordedSetIndex : null,
    );

    final group = current.supersetId;
    final recorded = justRecordedSetIndex != null && current.sessionSets.elementAtOrNull(justRecordedSetIndex) != null;
    if (recorded && group != null && group.isNotEmpty) {
      var start = exerciseIndex;
      while (start > 0 && exercises[start - 1].planned.supersetId == group) {
        start--;
      }
      WorkoutResumeProgress? earliest;
      for (var i = start; i < exercises.length && exercises[i].planned.supersetId == group; i++) {
        final next = remaining(i);
        if (next != null && (earliest == null || next.setIndex < earliest.setIndex)) earliest = next;
      }
      if (earliest != null) return earliest;
    }
    for (var offset = 0; offset < exercises.length; offset++) {
      final next = remaining((exerciseIndex + offset) % exercises.length);
      if (next != null) return next;
    }
    return null;
  }

  WorkoutExerciseExecution? _executionFor(Workout? workout, String id) {
    for (final execution in workout?.executions ?? const <WorkoutExerciseExecution>[]) {
      if (execution.plannedExerciseId == id) return execution;
    }
    return null;
  }

  WorkoutSetExecution? _recordedSet(WorkoutExerciseExecution? execution, String id) {
    for (final set in execution?.sets.reversed ?? const <WorkoutSetExecution>[]) {
      if (set.plannedSetId == id) return set;
    }
    return null;
  }
}
