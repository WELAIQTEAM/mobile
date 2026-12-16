import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';

class ChangeWorkoutSetInputUseCase {
  const ChangeWorkoutSetInputUseCase();

  WorkoutSetDrafts execute({
    required WorkoutSetInputTarget target,
    required List<WorkoutExercise> exercises,
    required WorkoutSetDrafts drafts,
    num? weight,
    int? repetitions,
  }) {
    final previous = drafts[target];
    switch (target) {
      case PlannedWorkoutSetInputTarget():
        final exercise = exercises.where((item) => item.planned.id == target.exerciseId).firstOrNull;
        if (exercise == null || !exercise.planned.sessionSets.any((set) => set.id == target.setId)) return drafts;
        final draft = (previous ?? const WorkoutSetDraft()).edited(weightKg: weight, repetitions: repetitions);
        return drafts.withPlanned(target.setId, draft);
      case ExtraWorkoutSetInputTarget():
        if (previous == null) return drafts;
        return drafts.withExtra(
          target.exerciseId,
          previous.edited(weightKg: weight, repetitions: repetitions),
          id: target.setId,
        );
    }
  }
}
