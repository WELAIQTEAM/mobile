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
  });

  final List<PlannedExercise> plan;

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
