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

  ({int done, int skipped, int total, List<WorkoutSegmentState> segments}) progressForList(
    Map<String, WorkoutSetOutcome> outcomes,
  ) {
    final planned = [for (final item in exercises) ...item.planned.sessionSets];
    final extra = {
      for (final execution in workout?.executions ?? const <WorkoutExerciseExecution>[])
        for (final set in execution.sets)
          if (set.plannedSetId == null) set.id: set.outcome,
    };
    final draftCount = drafts.extras.values.fold<int>(0, (sum, sets) => sum + sets.length);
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
      done:
          planned.where((set) => outcomes[set.id] == WorkoutSetOutcome.performed).length +
          extra.values.where((o) => o == WorkoutSetOutcome.performed).length,
      skipped:
          planned.where((set) => outcomes[set.id] == WorkoutSetOutcome.skipped).length +
          extra.values.where((o) => o == WorkoutSetOutcome.skipped).length,
      total: planned.length + extra.length + draftCount,
      segments: [for (var i = 0; i < exercises.length; i++) segment(i)],
    );
  }
}
