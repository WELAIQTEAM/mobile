import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_set_draft_repository.dart';

class ActivateWorkoutSetUseCase {
  const ActivateWorkoutSetUseCase(this._drafts);
  final WorkoutSetDraftRepository _drafts;

  Future<Either<Object, WorkoutSetDraft?>> execute(String workoutId, WorkoutProgress progress) async {
    final exercise = progress.exercise;
    final set = progress.set;
    if (workoutId.isEmpty || exercise == null || set == null || progress.recordedSet != null) return right(null);
    try {
      final drafts = await _drafts.list(workoutId);
      final matches = drafts.where((item) => item.plannedSetId == set.id);
      final now = DateTime.now().millisecondsSinceEpoch;
      final draft = matches.isEmpty
          ? WorkoutSetDraft(workoutId: workoutId, plannedExerciseId: exercise.id, plannedSetId: set.id, startedAtMs: now, lastOpenedAtMs: now)
          : matches.first.openedAt(now);
      await _drafts.save(draft);
      return right(draft);
    } catch (error) {
      return left(error);
    }
  }
}
