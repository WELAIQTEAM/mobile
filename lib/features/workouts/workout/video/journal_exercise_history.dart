import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_history.dart';

export 'package:fitai/features/workouts/domain/model/workout_exercise_history.dart';

extension ExerciseSessionDate on ExerciseSession {
  String get dateLabel => journalEditorDate(date);
}

String historyNumber(num n) => n == n.truncate() ? n.truncate().toString() : n.toString();

({String value, String unit}) exerciseResult(num? kg, int? reps, int? seconds, num? meters) {
  if (kg != null && kg > 0) return (value: historyNumber(kg), unit: reps == null ? 'kg' : 'kg × $reps');
  if (seconds != null) return (value: '$seconds', unit: 's');
  if (meters != null) return (value: historyNumber(meters), unit: 'm');
  return (value: reps?.toString() ?? '—', unit: reps == null ? '' : 'reps');
}
