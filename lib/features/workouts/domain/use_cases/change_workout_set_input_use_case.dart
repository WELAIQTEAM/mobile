import 'package:fitai/features/workouts/domain/model/change_workout_set_input_result.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';

class ChangeWorkoutSetInputUseCase {
  const ChangeWorkoutSetInputUseCase();

  ChangeWorkoutSetInputResult? execute({
    required WorkoutSetInputTarget target,
    required List<WorkoutExercise> exercises,
    required Map<String, ({int? weight, int? repetitions})> plannedInputs,
    required Map<String, List<({int id, int weight, int repetitions})>> extraInputs,
    int? weight,
    int? repetitions,
  }) {
    final changedWeight = weight?.clamp(0, 9999);
    final changedRepetitions = repetitions?.clamp(0, 9999);

    switch (target) {
      case PlannedWorkoutSetInputTarget():
        final exercise = exercises.where((item) => item.planned.id == target.exerciseId).firstOrNull;
        if (exercise == null || !exercise.planned.sessionSets.any((set) => set.id == target.setId)) return null;
        final previous = plannedInputs[target.setId];
        return ChangedPlannedWorkoutSetInput(
          inputs: Map.unmodifiable({
            ...plannedInputs,
            target.setId: (
              weight: changedWeight ?? previous?.weight,
              repetitions: changedRepetitions ?? previous?.repetitions,
            ),
          }),
        );
      case ExtraWorkoutSetInputTarget():
        final sets = extraInputs[target.exerciseId];
        if (sets == null || !sets.any((set) => set.id == target.setId)) return null;
        return ChangedExtraWorkoutSetInput(
          inputs: Map.unmodifiable({
            ...extraInputs,
            target.exerciseId: List.unmodifiable([
              for (final set in sets)
                if (set.id == target.setId)
                  (
                    id: set.id,
                    weight: changedWeight ?? set.weight,
                    repetitions: changedRepetitions ?? set.repetitions,
                  )
                else
                  set,
            ]),
          }),
        );
    }
  }
}
