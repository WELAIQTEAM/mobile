import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

enum WorkoutHistorySetKind { working, warmup, cooldown }

class WorkoutHistorySet {
  const WorkoutHistorySet({
    required this.id,
    required this.outcome,
    this.position,
    this.kind,
    this.weightKg,
    this.repetitions,
    this.durationSec,
    this.distanceM,
  });

  final String id;
  final WorkoutSetOutcome outcome;
  final int? position;
  final WorkoutHistorySetKind? kind;
  final num? weightKg;
  final int? repetitions;
  final int? durationSec;
  final num? distanceM;
}
