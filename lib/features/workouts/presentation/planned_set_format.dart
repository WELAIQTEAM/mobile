import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';

String overviewSetSummary(PlannedExercise item, {bool roundsShown = false}) {
  final sets = item.sessionSets;
  if (sets.isEmpty ||
      sets.any(
        (set) =>
            set.targetWeightKg == null ||
            set.reps == null ||
            set.targetDurationSec != null ||
            set.targetDistanceM != null,
      )) {
    if (item.sets.isNotEmpty && item.sets.every((set) => set.id.isEmpty)) {
      return item.sets.map(plannedSetTarget).join(' · ');
    }
    return plannedExerciseSummary(item, roundsShown: roundsShown);
  }

  final first = sets.first;
  final sameWeight = sets.every((set) => set.targetWeightKg == first.targetWeightKg);
  final identicalTargets = sameWeight && sets.every((set) => set.reps == first.reps);

  String target(int index) {
    final set = sets[index];
    if (sameWeight && index > 0) return '${set.reps}';
    final weight = set.targetWeightKg!;
    final number = weight == weight.truncate() ? weight.toInt() : weight;
    final unit = index == 0 ? '\u00a0kg' : '';
    return '$number$unit\u00a0×\u00a0${set.reps}';
  }

  if (identicalTargets) {
    final count = sets.length == 1 ? '1 set' : '${sets.length} sets';
    return '$count · ${target(0)}';
  }
  return List.generate(sets.length, target).join(', ');
}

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
  if (set.reps != null) {
    parts.add('${set.reps} reps');
  }
  if (set.targetDurationSec case final seconds?) {
    parts.add(seconds > 0 && seconds % 60 == 0 ? '${seconds ~/ 60} min' : '$seconds sec');
  }
  if (set.targetDistanceM != null) parts.add('${set.targetDistanceM} m');
  return parts.isEmpty ? 'As comfortable' : parts.join(' × ');
}
