class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.title,
    required this.status,
    this.scheduledDate,
    this.startedAtMs,
    this.finishedAtMs,
    this.notes,
  });

  final String id;
  final String title;
  final String status;
  final DateTime? scheduledDate;
  final int? startedAtMs;
  final int? finishedAtMs;
  final String? notes;

  Duration? get duration => startedAtMs == null || finishedAtMs == null
      ? null
      : Duration(milliseconds: finishedAtMs! - startedAtMs!);
}

class Workout extends WorkoutSummary {
  const Workout({
    required super.id,
    required super.title,
    required super.status,
    super.scheduledDate,
    super.startedAtMs,
    super.finishedAtMs,
    super.notes,
    required this.plan,
    this.executions = const [],
  });

  final List<PlannedExercise> plan;
  final List<WorkoutExerciseExecution> executions;

  int get workingSetCount => plan.fold(
    0,
    (sum, exercise) => sum + exercise.sets.where((set) => set.isWorking).length,
  );
}

class PlannedExercise {
  const PlannedExercise({
    required this.id,
    required this.exerciseId,
    required this.position,
    required this.sets,
    this.notes,
  });

  final String id;
  final String exerciseId;
  final int position;
  final String? notes;
  final List<PlannedSet> sets;

  List<PlannedSet> get workingSets =>
      sets.where((set) => set.isWorking).toList(growable: false);
}

class PlannedSet {
  const PlannedSet({
    required this.id,
    required this.position,
    required this.kind,
    this.minReps,
    this.maxReps,
    this.targetWeightKg,
    this.targetDurationSec,
    this.targetDistanceM,
  });

  final String id;
  final int position;
  final String kind;
  final int? minReps;
  final int? maxReps;
  final num? targetWeightKg;
  final int? targetDurationSec;
  final num? targetDistanceM;

  bool get isWorking => kind == 'working';
}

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

class WorkoutSetExecution {
  const WorkoutSetExecution({
    required this.id,
    required this.plannedSetId,
    required this.outcome,
    required this.kind,
    this.position,
    this.repetitions,
    this.weightKg,
    this.durationSec,
    this.distanceM,
  });

  final String id;
  final String? plannedSetId;
  final WorkoutSetOutcome outcome;
  final String? kind;
  final int? position;
  final int? repetitions;
  final num? weightKg;
  final int? durationSec;
  final num? distanceM;
}

enum WorkoutSetOutcome { performed, skipped }

class CompletionPreview {
  const CompletionPreview({required this.exercises, required this.sets, required this.emptyAdded});
  final List<String> exercises;
  final List<PendingSet> sets;
  final List<String> emptyAdded;
}

class PendingSet {
  const PendingSet({required this.exerciseExecutionId, required this.plannedSetId});
  final String exerciseExecutionId;
  final String plannedSetId;
}
