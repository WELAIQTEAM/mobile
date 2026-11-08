import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_set_draft_repository.dart';

class RestoredWorkoutProgress {
  const RestoredWorkoutProgress(this.resume, this.hasConflict);
  final WorkoutResumeProgress? resume;
  final bool hasConflict;
}

class RestoreWorkoutProgressUseCase {
  const RestoreWorkoutProgressUseCase(this._drafts);
  final WorkoutSetDraftRepository _drafts;

  Future<Either<Object, RestoredWorkoutProgress>> execute(Workout workout, List<WorkoutExercise> exercises) async {
    try {
      final drafts = await _drafts.list(workout.id);
      drafts.sort((a, b) {
        if ((a.finishedAtMs != null) != (b.finishedAtMs != null)) return a.finishedAtMs != null ? -1 : 1;
        return b.lastOpenedAtMs.compareTo(a.lastOpenedAtMs);
      });
      WorkoutResumeProgress? resume;
      var conflict = false;
      for (final draft in drafts) {
        if (workout.status == 'finished' && draft.finishedAtMs == null) {
          await _drafts.delete(draft.workoutId, draft.plannedSetId);
          continue;
        }
        final sets = workout.executions.where((item) => item.plannedExerciseId == draft.plannedExerciseId)
            .expand((item) => item.sets).where((item) => item.plannedSetId == draft.plannedSetId);
        if (sets.isNotEmpty) {
          final recorded = sets.last;
          if (draft.finishedAtMs == null || (recorded.startedAtMs == draft.startedAtMs &&
              recorded.finishedAtMs == draft.finishedAtMs && recorded.repetitions == draft.repetitions &&
              recorded.weightKg == draft.weightKg)) {
            await _drafts.delete(draft.workoutId, draft.plannedSetId);
          } else {
            conflict = true;
          }
          continue;
        }
        if (resume != null || workout.status == 'finished') continue;
        final exerciseIndex = exercises.indexWhere((item) => item.planned.id == draft.plannedExerciseId);
        if (exerciseIndex < 0) continue;
        final setIndex = exercises[exerciseIndex].planned.workingSets.indexWhere((item) => item.id == draft.plannedSetId);
        if (setIndex < 0) continue;
        final set = exercises[exerciseIndex].planned.workingSets[setIndex];
        resume = WorkoutResumeProgress(exerciseIndex: exerciseIndex, setIndex: setIndex,
            weightKg: draft.weightKg ?? set.targetWeightKg?.round() ?? 80,
            repetitions: draft.repetitions ?? set.minReps ?? 7);
      }
      return right(RestoredWorkoutProgress(resume, conflict));
    } catch (error) {
      return left(error);
    }
  }
}
