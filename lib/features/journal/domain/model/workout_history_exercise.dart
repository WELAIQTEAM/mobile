import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';

enum WorkoutHistoryExerciseOutcome { performed, skipped, pending }

class WorkoutHistoryExercise {
  const WorkoutHistoryExercise({
    required this.id,
    required this.outcome,
    required this.sets,
    this.exerciseId,
    this.name,
    this.position,
    this.muscles = const [],
  });

  final String id;
  final String? exerciseId;
  final String? name;
  final WorkoutHistoryExerciseOutcome outcome;
  final int? position;
  final List<ExerciseMuscle> muscles;
  final List<WorkoutHistorySet> sets;
}
