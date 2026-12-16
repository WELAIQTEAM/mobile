import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';

class AddExtraWorkoutSetUseCase {
  const AddExtraWorkoutSetUseCase();

  WorkoutSetDrafts execute({
    required Workout? workout,
    required List<WorkoutExercise> exercises,
    required int exerciseIndex,
    required int currentExerciseIndex,
    required int currentSetIndex,
    required WorkoutSetDrafts drafts,
  }) {
    final selected = exercises.elementAtOrNull(exerciseIndex)?.planned;
    if (workout?.status != 'in_progress' || selected == null) return drafts;

    final group = selected.supersetId;
    var updated = drafts;
    for (final (index, item) in exercises.indexed) {
      final exercise = item.planned;
      if (index != exerciseIndex && (group == null || group.isEmpty || exercise.supersetId != group)) continue;
      final sets = exercise.sessionSets;
      final source = index == currentExerciseIndex ? sets.elementAtOrNull(currentSetIndex) : sets.lastOrNull;
      final previous = drafts.extras[exercise.id]?.values.lastOrNull ?? (source == null ? null : drafts.forSet(source));
      updated = updated.withExtra(
        exercise.id,
        WorkoutSetDraft(weightKg: previous?.weightKg, repetitions: previous?.repetitions),
      );
    }
    return updated;
  }
}
