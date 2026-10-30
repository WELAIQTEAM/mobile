import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';

class WorkoutProgress {
  const WorkoutProgress({
    required this.exercise,
    required this.set,
    required this.execution,
    required this.recordedSet,
    required this.unrecordedSetIds,
    required this.resume,
  });

  final PlannedExercise? exercise;
  final PlannedSet? set;
  final WorkoutExerciseExecution? execution;
  final WorkoutSetExecution? recordedSet;
  final List<String> unrecordedSetIds;
  final WorkoutResumeProgress? resume;
}

class WorkoutResumeProgress {
  const WorkoutResumeProgress({
    required this.exerciseIndex,
    required this.setIndex,
    required this.weightKg,
    required this.repetitions,
  });

  final int exerciseIndex;
  final int setIndex;
  final int weightKg;
  final int repetitions;
}
