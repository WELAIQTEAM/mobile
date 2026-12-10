import 'package:fitai/features/workouts/domain/model/planned_set.dart';

class PlannedExercise {
  const PlannedExercise({
    required this.id,
    required this.exerciseId,
    required this.position,
    required this.sets,
    this.notes,
    this.supersetId,
    this.restSeconds = 0,
  });

  final String id;
  final String exerciseId;
  final int position;
  final int restSeconds;
  final String? notes;
  final String? supersetId;
  final List<PlannedSet> sets;

  PlannedExercise forPreview(int position, String? replacementId, {bool detach = false}) => PlannedExercise(
    id: id,
    exerciseId: replacementId ?? exerciseId,
    position: position,
    sets: sets,
    restSeconds: restSeconds,
    notes: notes,
    supersetId: detach ? null : supersetId,
  );

  bool supportsTargets(String measurementType) => sets.every((set) {
    final reps = set.minReps != null && set.maxReps != null;
    final timed = set.targetDurationSec != null;
    final distance = set.targetDistanceM != null;
    final weight = set.targetWeightKg != null;
    return switch (measurementType) {
      'reps' => reps && !timed && !distance,
      'reps_weight' => reps && weight && !timed && !distance,
      'duration' => timed && !reps && !weight,
      'distance_duration' => timed && distance && !reps && !weight,
      _ => false,
    };
  });

  List<PlannedSet> get workingSets => sets.where((set) => set.isWorking).toList(growable: false);

  /// Warm-up and cool-down exercises can consist entirely of phase-specific sets.
  List<PlannedSet> get sessionSets {
    if (sets.every((set) => set.kind == 'warmup') || sets.every((set) => set.kind == 'cooldown')) return sets;
    return workingSets;
  }
}
