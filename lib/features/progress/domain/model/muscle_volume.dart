import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

/// Sets belong to one primary muscle, but volume is shared across all positive contributions.
class MuscleVolume {
  final _kg = <int, double>{};

  double? operator [](int muscleId) => _kg[muscleId];

  static int? primary(List<ExerciseMuscle> muscles) {
    ExerciseMuscle? best;
    for (final m in muscles) {
      if (m.displayPercentage > 0 && (best == null || m.displayPercentage > best.displayPercentage)) best = m;
    }
    return best?.muscleId;
  }

  void add(List<ExerciseMuscle> muscles, double kg) {
    if (kg <= 0) return;
    final positive = muscles.where((m) => m.displayPercentage > 0);
    final total = positive.fold<num>(0, (sum, m) => sum + m.displayPercentage);
    if (total == 0) return;
    for (final m in positive) {
      _kg[m.muscleId] = (_kg[m.muscleId] ?? 0.0) + kg * m.displayPercentage / total;
    }
  }
}

/// Volume includes warm-up and cool-down. Weekly targets count only working sets.
({int performed, int working, double kg}) performedTotals(WorkoutHistoryExercise exercise) {
  var performed = 0, working = 0;
  var kg = 0.0;
  for (final set in exercise.sets) {
    if (set.outcome != WorkoutSetOutcome.performed) continue;
    performed++;
    if (set.kind == null || set.kind == WorkoutHistorySetKind.working) working++;
    kg += (set.weightKg ?? 0) * (set.repetitions ?? 0);
  }
  return (performed: performed, working: working, kg: kg);
}
