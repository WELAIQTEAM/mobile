import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_set_draft_repository.dart';

class SaveWorkoutSetDraftUseCase {
  const SaveWorkoutSetDraftUseCase(this._repository);

  final WorkoutSetDraftRepository _repository;

  Future<void> execute(WorkoutSetDraft draft) => _repository.save(draft);
}
