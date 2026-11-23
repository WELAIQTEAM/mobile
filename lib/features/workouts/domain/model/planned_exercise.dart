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

  List<PlannedSet> get workingSets => sets.where((set) => set.isWorking).toList(growable: false);

  /// Warm-up and cool-down exercises can consist entirely of phase-specific sets.
  List<PlannedSet> get sessionSets {
    if (sets.every((set) => set.kind == 'warmup') || sets.every((set) => set.kind == 'cooldown')) return sets;
    return workingSets;
  }
}
