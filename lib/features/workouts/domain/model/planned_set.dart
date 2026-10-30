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
