import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

enum WorkoutListSort {
  scheduledAscending('scheduledAt:asc'),
  scheduledDescending('scheduledAt:desc');

  const WorkoutListSort(this.value);
  final String value;
}

class Workout extends WorkoutSummary {
  const Workout({
    super.programId,
    this.templateId,
    required super.id,
    required super.title,
    required super.status,
    super.scheduledDate,
    super.startedAt,
    super.finishedAt,
    super.notes,
    required this.plan,
    this.executions = const [],
    super.exercises,
  });

  final String? templateId;
  final List<PlannedExercise> plan;
  final List<WorkoutExerciseExecution> executions;

  Workout withoutSetExecution(String setId) => Workout(
    id: id,
    programId: programId,
    templateId: templateId,
    title: title,
    status: status,
    scheduledDate: scheduledDate,
    startedAt: startedAt,
    finishedAt: finishedAt,
    notes: notes,
    exercises: exercises,
    plan: plan,
    executions: List.unmodifiable(executions.map((execution) => execution.withoutSet(setId))),
  );

  int get workingSetCount => plan.fold(
    0,
    (sum, exercise) => sum + exercise.sets.where((set) => set.isWorking).length,
  );

  Map<String, double> get exerciseCompletion {
    if (status != 'in_progress' && status != 'finished') return const {};
    final performed = <String, Set<String>>{};
    for (final execution in executions) {
      final exerciseId = execution.plannedExerciseId;
      if (exerciseId == null) continue;
      final ids = performed.putIfAbsent(exerciseId, () => <String>{});
      for (final set in execution.sets) {
        final id = set.plannedSetId;
        if (id != null && set.outcome == WorkoutSetOutcome.performed) ids.add(id);
      }
    }
    final completion = <String, double>{};
    for (final exercise in plan) {
      final working = exercise.workingSets;
      final planned = (working.isEmpty ? exercise.sets : working).map((set) => set.id).toSet();
      final logged = performed[exercise.id];
      completion[exercise.id] = logged == null || planned.isEmpty
          ? 0
          : planned.where(logged.contains).length / planned.length;
    }
    return completion;
  }
}
