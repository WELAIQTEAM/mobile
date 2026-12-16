import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class ExerciseSession {
  const ExerciseSession(this.id, this.date, this.title, this.sets, {this.skipped = false});

  final String id, title;
  final DateTime date;
  final List<WorkoutHistorySet> sets;
  final bool skipped;

  Iterable<WorkoutHistorySet> get performed => sets.where((s) => s.outcome == WorkoutSetOutcome.performed);
}

typedef JournalHistory = ({List<ExerciseSession> sessions, String? bestWorkoutId});
