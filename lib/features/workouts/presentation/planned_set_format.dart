import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';

String plannedExerciseSummary(PlannedExercise item, {bool roundsShown = false}) {
  final working = item.workingSets.isEmpty ? item.sets : item.workingSets;
  if (working.isEmpty) return 'No sets planned';
  final target = plannedSetTarget(working.first);
  if (working.length == 1) return target;
  if (working.skip(1).any((set) => plannedSetTarget(set) != target)) return '${working.length} sets · $target';
  return roundsShown ? target : '$target × ${working.length} sets';
}

String plannedSetTarget(PlannedSet set) {
  final parts = <String>[];
  if (set.targetWeightKg != null) parts.add('${set.targetWeightKg} kg');
  if (set.minReps != null) {
    final range = set.maxReps == null || set.maxReps == set.minReps
        ? '${set.minReps}'
        : '${set.minReps}–${set.maxReps}';
    parts.add('$range reps');
  }
  if (set.targetDurationSec case final seconds?) {
    parts.add(seconds > 0 && seconds % 60 == 0 ? '${seconds ~/ 60} min' : '$seconds sec');
  }
  if (set.targetDistanceM != null) parts.add('${set.targetDistanceM} m');
  return parts.isEmpty ? 'As comfortable' : parts.join(' × ');
}
