import 'package:fitai/features/workouts/domain/model/exercise.dart';

class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.title,
    required this.status,
    this.scheduledDate,
    this.startedAt,
    this.finishedAt,
    this.notes,
    this.exercises = const [],
  });

  final String id;
  final String title;
  final String status;
  final DateTime? scheduledDate;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? notes;
  final List<Exercise> exercises;

  List<int> get muscleIdsByEngagement {
    final totals = <int, num>{};
    for (final exercise in exercises) {
      for (final muscle in exercise.muscles) {
        totals.update(
          muscle.muscleId,
          (value) => value + muscle.displayPercentage,
          ifAbsent: () => muscle.displayPercentage,
        );
      }
    }
    final ids = totals.keys.toList()
      ..sort((a, b) {
        final byTotal = totals[b]!.compareTo(totals[a]!);
        return byTotal != 0 ? byTotal : a.compareTo(b);
      });
    return List.unmodifiable(ids);
  }

  Duration? get duration => startedAt == null || finishedAt == null ? null : finishedAt!.difference(startedAt!);
}
