import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';

class WorkoutExercise {
  const WorkoutExercise(this.planned, this.exercise);

  final PlannedExercise planned;
  final Exercise exercise;

  /// A cleared execution note must not bring back the plan or a previous session's note.
  ({String? executionId, String? text}) noteIn(Workout? workout) {
    final execution = workout?.executions.where((row) => row.plannedExerciseId == planned.id).firstOrNull;
    final plannedNote = planned.notes;
    return (
      executionId: execution?.id,
      text: execution?.notes ?? (plannedNote != null && plannedNote.isNotEmpty ? plannedNote : null),
    );
  }
}

/// Exclusive end of a contiguous group. Standalone rows each form their own group.
int workoutGroupEnd(List<WorkoutExercise> exercises, int start) {
  final id = exercises[start].planned.supersetId;
  var end = start + 1;
  if (id == null || id.isEmpty) return end;
  while (end < exercises.length && exercises[end].planned.supersetId == id) {
    end++;
  }
  return end;
}

class WorkoutOverviewContent {
  const WorkoutOverviewContent({
    required this.workout,
    required this.exercises,
  });

  final Workout workout;
  final List<WorkoutExercise> exercises;
}
