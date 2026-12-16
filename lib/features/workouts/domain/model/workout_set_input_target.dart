import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';

sealed class WorkoutSetInputTarget {
  const WorkoutSetInputTarget();
  String get exerciseId;
  String get statusKey;

  bool isRecordedIn(Iterable<WorkoutExerciseExecution> executions) {
    for (final entry in executions) {
      if (entry.plannedExerciseId != exerciseId) continue;
      if (entry.outcome == 'skipped') return true;
      if (this case PlannedWorkoutSetInputTarget(:final setId)) {
        if (entry.sets.any((set) => set.plannedSetId == setId)) return true;
      }
    }
    return false;
  }
}

class PlannedWorkoutSetInputTarget extends WorkoutSetInputTarget {
  const PlannedWorkoutSetInputTarget(this.exerciseId, this.setId);

  @override
  final String exerciseId;
  final String setId;
  @override
  String get statusKey => 'planned:$exerciseId:$setId';
}

class ExtraWorkoutSetInputTarget extends WorkoutSetInputTarget {
  const ExtraWorkoutSetInputTarget(this.exerciseId, this.setId);

  @override
  final String exerciseId;
  final int setId;
  @override
  String get statusKey => 'extra:$exerciseId:$setId';
}
