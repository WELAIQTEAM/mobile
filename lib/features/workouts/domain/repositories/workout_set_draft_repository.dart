import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';

abstract interface class WorkoutSetDraftRepository {
  Future<List<WorkoutSetDraft>> list(String workoutId);
  Future<void> save(WorkoutSetDraft draft);
  Future<void> delete(String workoutId, String plannedSetId);
}
