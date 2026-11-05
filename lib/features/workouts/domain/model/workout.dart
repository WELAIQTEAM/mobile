import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';

class Workout extends WorkoutSummary {
  const Workout({
    required super.id,
    required super.title,
    required super.status,
    super.scheduledDate,
    super.startedAt,
    super.finishedAt,
    super.notes,
    required this.plan,
    this.executions = const [],
    this.exercises = const [],
  });

  final List<PlannedExercise> plan;
  final List<WorkoutExerciseExecution> executions;
  final List<Exercise> exercises;

  int get workingSetCount => plan.fold(
    0,
    (sum, exercise) => sum + exercise.sets.where((set) => set.isWorking).length,
  );
}
