import 'package:fitai/features/workouts/domain/model/planned_set.dart';

class PlannedExercise {
  const PlannedExercise({
    required this.id,
    required this.exerciseId,
    required this.position,
    required this.sets,
    this.notes,
    this.supersetId,
  });

  final String id;
  final String exerciseId;
  final int position;
  final String? notes;
  final String? supersetId;
  final List<PlannedSet> sets;

  List<PlannedSet> get workingSets => sets.where((set) => set.isWorking).toList(growable: false);
}
