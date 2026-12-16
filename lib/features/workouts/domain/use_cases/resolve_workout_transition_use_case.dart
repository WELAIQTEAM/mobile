import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_transition.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';

class ResolveWorkoutTransitionUseCase {
  const ResolveWorkoutTransitionUseCase(this._progress);

  final ResolveWorkoutProgressUseCase _progress;

  /// Resume follows plan order. A refresh during rest only needs the end-of-plan decision.
  WorkoutTransition? fromSnapshot({
    required List<WorkoutExercise> exercises,
    required Workout workout,
    required WorkoutSessionMode mode,
  }) {
    final resume = _progress.resume(exercises: exercises, workout: workout);
    if (resume != null) return WorkoutAdvanceToSet(resume);
    if (!exercises.any((item) => item.planned.sessionSets.isNotEmpty)) return null;
    return _end(mode);
  }

  /// An extra set alone cannot complete the plan. Its refresh may also
  /// confirm a planned set recorded concurrently.
  WorkoutPlanEnd? afterRecording({
    required List<WorkoutExercise> exercises,
    required Workout workout,
    required WorkoutSessionMode mode,
    required WorkoutSetInputTarget target,
    required bool restingAfterSet,
  }) {
    if (target is ExtraWorkoutSetInputTarget && !restingAfterSet) return null;
    final step = fromSnapshot(exercises: exercises, workout: workout, mode: mode);
    return step is WorkoutPlanEnd ? step : null;
  }

  /// Undoing another row must leave the current rest intact. Once the list
  /// has reached the end of the plan, any reopened planned row can resume it.
  WorkoutResumeProgress? afterRemoval({
    required List<WorkoutExercise> exercises,
    required Workout workout,
    required String? plannedSetId,
    required int exerciseIndex,
    required int setIndex,
    required bool resting,
    required bool recorded,
  }) {
    if (!recorded || plannedSetId == null) return null;
    final selected = exercises.elementAtOrNull(exerciseIndex)?.planned.sessionSets.elementAtOrNull(setIndex);
    if (resting && selected?.id != plannedSetId) return null;
    return _progress.resume(exercises: exercises, workout: workout);
  }

  /// The rest preview, timer and skip action use the same destination.
  WorkoutTransition afterRest({
    required List<WorkoutExercise> exercises,
    required Workout? workout,
    required int exerciseIndex,
    required int setIndex,
    required bool recorded,
    required WorkoutSessionMode mode,
  }) {
    if (!recorded || exercises.elementAtOrNull(exerciseIndex)?.planned.sessionSets.elementAtOrNull(setIndex) == null) {
      return WorkoutContinueSelection(_planned(exercises, exerciseIndex, setIndex));
    }
    if (workout == null) {
      final next = _planned(exercises, exerciseIndex, setIndex + 1) ?? _planned(exercises, exerciseIndex + 1, 0);
      return next == null ? _end(mode) : WorkoutAdvanceToSet(next);
    }
    final next = _progress.nextSet(
      exercises: exercises,
      workout: workout,
      exerciseIndex: exerciseIndex,
      justRecordedSetIndex: setIndex,
    );
    return next == null ? _end(mode) : WorkoutAdvanceToSet(next);
  }

  WorkoutPlanEnd _end(WorkoutSessionMode mode) => switch (mode) {
    WorkoutSessionMode.list => WorkoutPlanEnd.waitForFinish,
    WorkoutSessionMode.video => WorkoutPlanEnd.finishAutomatically,
  };

  WorkoutResumeProgress? _planned(List<WorkoutExercise> exercises, int exerciseIndex, int setIndex) {
    final set = exercises.elementAtOrNull(exerciseIndex)?.planned.sessionSets.elementAtOrNull(setIndex);
    if (set == null) return null;
    return WorkoutResumeProgress(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      weightKg: set.targetWeightKg,
      repetitions: set.reps ?? 0,
    );
  }
}
