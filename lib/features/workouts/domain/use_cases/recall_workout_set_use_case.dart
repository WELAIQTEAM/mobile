import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class RecallWorkoutSetUseCase {
  const RecallWorkoutSetUseCase();

  static PlannedWorkoutSetInputTarget? targetFor({
    required Workout? workout,
    required String exerciseId,
    required PlannedExercise? currentExercise,
    required int currentSetIndex,
  }) {
    if (workout == null || workout.status != 'in_progress') return null;
    if (currentExercise == null || currentExercise.id != exerciseId) return null;
    final set = currentExercise.sessionSets.elementAtOrNull(currentSetIndex);
    if (set == null) return null;
    final target = PlannedWorkoutSetInputTarget(exerciseId, set.id);
    if (target.isRecordedIn(workout.executions)) return null;
    return target;
  }

  ({PlannedWorkoutSetInputTarget target, WorkoutSetDraft draft})? execute({
    required Workout? workout,
    required String exerciseId,
    required PlannedExercise? currentExercise,
    required int currentSetIndex,
    required WorkoutHistorySet source,
  }) {
    if (source.outcome != WorkoutSetOutcome.performed) return null;
    final target = targetFor(
      workout: workout,
      exerciseId: exerciseId,
      currentExercise: currentExercise,
      currentSetIndex: currentSetIndex,
    );
    if (target == null) return null;
    return (
      target: target,
      draft: WorkoutSetDraft(
        weightKg: source.weightKg,
        repetitions: source.repetitions,
        durationSec: source.durationSec,
        distanceM: source.distanceM,
      ),
    );
  }
}
