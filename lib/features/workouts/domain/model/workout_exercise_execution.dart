import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';

class WorkoutExerciseExecution {
  const WorkoutExerciseExecution({
    required this.id,
    required this.plannedExerciseId,
    required this.actualExerciseId,
    required this.outcome,
    required this.sets,
    this.position,
    this.notes,
  });

  final String id;
  final String? plannedExerciseId;
  final String? actualExerciseId;
  final String outcome;
  final int? position;
  final String? notes;
  final List<WorkoutSetExecution> sets;
}
