import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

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
    this.startedAtMs,
    this.finishedAtMs,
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
  final int? startedAtMs;
  final int? finishedAtMs;
}
