import 'package:fitai/features/workouts/domain/model/exercise.dart';

List<int> muscleIdsByEngagement(Iterable<ExerciseMuscle> muscles) {
  final totals = <int, num>{};
  for (final muscle in muscles) {
    totals.update(
      muscle.muscleId,
      (value) => value + muscle.displayPercentage,
      ifAbsent: () => muscle.displayPercentage,
    );
  }
  final ids = totals.keys.toList()
    ..sort((a, b) {
      final byTotal = totals[b]!.compareTo(totals[a]!);
      return byTotal != 0 ? byTotal : a.compareTo(b);
    });
  return List.unmodifiable(ids);
}
