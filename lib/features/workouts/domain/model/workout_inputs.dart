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
