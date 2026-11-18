class PlannedExerciseInput {
  const PlannedExerciseInput({required this.exerciseId, this.notes, this.sets, this.restSeconds});
  final String exerciseId;
  final int? restSeconds;
  final String? notes;
  final List<PlannedSetInput>? sets;
}

class PlannedSetInput {
  const PlannedSetInput({
    this.setKind,
    this.minReps,
    this.maxReps,
    this.targetWeightKg,
    this.targetDurationSec,
    this.targetDistanceM,
  });
  final String? setKind;
  final int? minReps;
  final int? maxReps;
  final num? targetWeightKg;
  final int? targetDurationSec;
  final num? targetDistanceM;
}

class SetExecutionInput {
  const SetExecutionInput({
    required this.outcome,
    this.plannedSetId,
    this.setKind,
    this.reps,
    this.weightKg,
    this.durationSec,
    this.distanceM,
    this.startedAtMs,
    this.finishedAtMs,
  });
  final String outcome;
  final String? plannedSetId;
  final String? setKind;
  final int? reps;
  final num? weightKg;
  final int? durationSec;
  final num? distanceM;
  final int? startedAtMs;
  final int? finishedAtMs;
}
