class PlannedSet {
  const PlannedSet({
    required this.id,
    required this.position,
    required this.kind,
    this.reps,
    this.targetWeightKg,
    this.targetDurationSec,
    this.targetDistanceM,
  });

  final String id;
  final int position;
  final String kind;
  final int? reps;
  final num? targetWeightKg;
  final int? targetDurationSec;
  final num? targetDistanceM;

  bool get isWorking => kind == 'working';
}
