import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/muscle_engagement.dart' as engagement;

class WorkoutHistory {
  const WorkoutHistory({
    this.programId,
    required this.templateId,
    required this.id,
    required this.title,
    required this.startedAt,
    required this.finishedAt,
    required this.exercises,
  });

  final String? programId;
  final String templateId;
  final String id;
  final String title;
  final DateTime startedAt;
  final DateTime finishedAt;
  final List<WorkoutHistoryExercise> exercises;

  List<int> get muscleIdsByEngagement =>
      engagement.muscleIdsByEngagement(exercises.expand((exercise) => exercise.muscles));

  Duration get duration => finishedAt.difference(startedAt);

  num? get volumeKg {
    num? volume;
    for (final exercise in exercises) {
      for (final set in exercise.sets) {
        if (set.outcome == WorkoutSetOutcome.performed && set.weightKg != null && set.repetitions != null) {
          volume = (volume ?? 0) + set.weightKg! * set.repetitions!;
        }
      }
    }
    return volume;
  }
}
