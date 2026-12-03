import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/muscle_engagement.dart' as engagement;

class WorkoutSummary {
  const WorkoutSummary({
    this.programId,
    required this.id,
    required this.title,
    required this.status,
    this.scheduledDate,
    this.startedAt,
    this.finishedAt,
    this.notes,
    this.exercises = const [],
  });

  final String? programId;
  final String id;
  final String title;
  final String status;
  final DateTime? scheduledDate;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? notes;
  final List<Exercise> exercises;

  List<int> get muscleIdsByEngagement =>
      engagement.muscleIdsByEngagement(exercises.expand((exercise) => exercise.muscles));

  Duration? get duration => startedAt == null || finishedAt == null ? null : finishedAt!.difference(startedAt!);
}
