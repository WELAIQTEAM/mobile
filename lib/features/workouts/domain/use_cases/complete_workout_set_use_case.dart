import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_set_draft_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class CompleteWorkoutSetFailure {
  const CompleteWorkoutSetFailure({this.cause, this.draft, this.conflict = false});
  final Object? cause;
  final WorkoutSetDraft? draft;
  final bool conflict;
}

class CompletedWorkoutSet {
  const CompletedWorkoutSet(this.id, this.startedAtMs, this.finishedAtMs, this.workout);
  final String id;
  final int? startedAtMs;
  final int? finishedAtMs;
  final Workout? workout;
}

class CompleteWorkoutSetUseCase {
  const CompleteWorkoutSetUseCase(this._drafts, this._logSet, this._getWorkout, this._resolveProgress);
  final WorkoutSetDraftRepository _drafts;
  final LogWorkoutSetUseCase _logSet;
  final GetWorkoutByIdUseCase _getWorkout;
  final ResolveWorkoutProgressUseCase _resolveProgress;

  Future<Either<CompleteWorkoutSetFailure, CompletedWorkoutSet>> execute({
    required String workoutId, required WorkoutProgress progress, required List<WorkoutExercise> exercises,
    required int exerciseIndex, required int setIndex, required WorkoutSetDraft? activeDraft,
    required String? editingSetId, required int repetitions, required int weightKg,
    int? lastStartedAtMs, int? lastFinishedAtMs,
  }) async {
    var draft = activeDraft;
    try {
      var current = progress;
      final exercise = current.exercise;
      final set = current.set;
      if (exercise == null || set == null || (editingSetId == null && draft == null)) {
        return left(CompleteWorkoutSetFailure(draft: draft));
      }
      if (editingSetId == null && draft != null) {
        if (draft.finishedAtMs != null) {
          final loaded = await _getWorkout.execute(workoutId);
          final failure = loaded.fold((failure) => failure, (_) => null);
          if (failure != null) return left(CompleteWorkoutSetFailure(cause: failure.cause, draft: draft));
          final workout = loaded.getOrElse(() => throw StateError('Missing workout'));
          current = _resolveProgress.execute(exercises: exercises, workout: workout, exerciseIndex: exerciseIndex, setIndex: setIndex);
          final recorded = current.recordedSet;
          if (recorded != null) {
            if (recorded.startedAtMs != draft.startedAtMs || recorded.finishedAtMs != draft.finishedAtMs ||
                recorded.repetitions != draft.repetitions || recorded.weightKg != draft.weightKg) {
              return left(CompleteWorkoutSetFailure(draft: draft, conflict: true));
            }
            await _drafts.delete(draft.workoutId, draft.plannedSetId);
            return right(CompletedWorkoutSet(recorded.id, draft.startedAtMs, draft.finishedAtMs, workout));
          }
        }
        draft = draft.completed(finishedAtMs: DateTime.now().millisecondsSinceEpoch, repetitions: repetitions,
            weightKg: weightKg, executionId: current.execution?.id);
        await _drafts.save(draft);
      }
      final recorded = current.recordedSet;
      final result = await _logSet.execute(workoutId: workoutId, exercise: exercise, set: set,
          editingSetId: editingSetId,
          repetitions: draft?.repetitions ?? repetitions, weightKg: draft?.weightKg ?? weightKg,
          startedAtMs: draft?.startedAtMs ?? recorded?.startedAtMs ?? lastStartedAtMs,
          finishedAtMs: draft?.finishedAtMs ?? recorded?.finishedAtMs ?? lastFinishedAtMs);
      final failure = result.fold((failure) => failure, (_) => null);
      if (failure != null) {
        final cause = failure.cause.cause;
        if (draft != null && cause is RestApiErrorResponse && cause.statusCode == 422) {
          final editableDraft = draft.editable();
          await _drafts.save(editableDraft);
          draft = editableDraft;
        }
        return left(CompleteWorkoutSetFailure(cause: failure.cause, draft: draft));
      }
      if (draft != null) await _drafts.delete(draft.workoutId, draft.plannedSetId);
      return right(CompletedWorkoutSet(result.getOrElse(() => ''), draft?.startedAtMs ?? recorded?.startedAtMs ?? lastStartedAtMs,
          draft?.finishedAtMs ?? recorded?.finishedAtMs ?? lastFinishedAtMs, null));
    } catch (error) {
      return left(CompleteWorkoutSetFailure(cause: error, draft: draft));
    }
  }
}
