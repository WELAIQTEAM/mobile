import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';

extension WorkoutListProgress on WorkoutViewState {
  Map<String, WorkoutSetOutcome> get listSetOutcomes {
    final skipped = {
      for (final entry in workout?.executions ?? const <WorkoutExerciseExecution>[])
        if (entry.outcome == 'skipped') entry.plannedExerciseId,
    };
    return {
      for (final item in exercises)
        if (skipped.contains(item.planned.id))
          for (final set in item.planned.sessionSets) set.id: WorkoutSetOutcome.skipped,
      for (final execution in workout?.executions ?? const <WorkoutExerciseExecution>[])
        for (final set in execution.sets)
          if (set.plannedSetId != null) set.plannedSetId!: set.outcome,
    };
  }

  ({String elapsed, int done, int total, List<WorkoutSegmentState> segments}) progressForList(
    Map<String, WorkoutSetOutcome> outcomes, {
    bool padMinutes = true,
  }) {
    final planned = [for (final item in exercises) ...item.planned.sessionSets];
    final extraDone = {
      for (final execution in workout?.executions ?? const <WorkoutExerciseExecution>[])
        for (final set in execution.sets)
          if (set.plannedSetId == null && set.outcome == WorkoutSetOutcome.performed) set.id,
    };
    final drafts = extraSetInputs.values.fold<int>(0, (sum, sets) => sum + sets.length);
    final start = workout?.startedAt;
    final end = workout?.finishedAt ?? DateTime.now();
    final seconds = start == null || end.isBefore(start) ? 0 : end.difference(start).inSeconds;
    WorkoutSegmentState segment(int index) {
      final sets = exercises[index].planned.sessionSets;
      if ((sets.isNotEmpty && sets.every((set) => outcomes[set.id] == WorkoutSetOutcome.performed)) ||
          (index == exerciseIndex &&
              phase == WorkoutPhase.set &&
              workout?.status == 'in_progress' &&
              setNumber > 0 &&
              setNumber <= sets.length &&
              !outcomes.containsKey(sets[setNumber - 1].id))) {
        return WorkoutSegmentState.highlighted;
      }
      return sets.any((set) => outcomes.containsKey(set.id))
          ? WorkoutSegmentState.partial
          : WorkoutSegmentState.waiting;
    }

    return (
      elapsed:
          '${(seconds ~/ 60).toString().padLeft(padMinutes ? 2 : 1, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
      done: planned.where((set) => outcomes[set.id] == WorkoutSetOutcome.performed).length + extraDone.length,
      total: planned.length + extraDone.length + drafts,
      segments: [for (var i = 0; i < exercises.length; i++) segment(i)],
    );
  }
}
