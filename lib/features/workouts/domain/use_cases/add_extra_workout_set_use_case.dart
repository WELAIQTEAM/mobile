import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class AddExtraWorkoutSetUseCase {
  const AddExtraWorkoutSetUseCase();

  Map<String, List<({int id, int weight, int repetitions})>> execute({
    required Workout? workout,
    required List<WorkoutExercise> exercises,
    required int exerciseIndex,
    required int currentExerciseIndex,
    required int currentWeightKg,
    required int currentRepetitions,
    required Map<String, List<({int id, int weight, int repetitions})>> extraSetInputs,
  }) {
    if (workout?.status == 'finished' || exerciseIndex < 0 || exerciseIndex >= exercises.length) {
      return extraSetInputs;
    }

    var nextId = 0;
    for (final sets in extraSetInputs.values) {
      for (final set in sets) {
        if (set.id >= nextId) nextId = set.id + 1;
      }
    }

    // TODO: Discuss coordinating set changes across exercises in a superset.
    final supersetId = exercises[exerciseIndex].planned.supersetId;
    final inputs = Map<String, List<({int id, int weight, int repetitions})>>.of(extraSetInputs);
    for (var index = 0; index < exercises.length; index++) {
      final exercise = exercises[index].planned;
      if (index != exerciseIndex && (supersetId == null || supersetId.isEmpty || exercise.supersetId != supersetId)) {
        continue;
      }
      final last = exercise.sessionSets.lastOrNull;
      final existing = inputs[exercise.id] ?? const [];
      final input = (
        id: nextId++,
        weight:
            existing.lastOrNull?.weight ??
            (index == currentExerciseIndex ? currentWeightKg : last?.targetWeightKg?.round() ?? 0),
        repetitions:
            existing.lastOrNull?.repetitions ??
            (index == currentExerciseIndex ? currentRepetitions : last?.minReps ?? 0),
      );
      inputs[exercise.id] = List.unmodifiable([...existing, input]);
    }
    return Map.unmodifiable(inputs);
  }
}
