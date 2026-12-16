import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';

typedef ProgressRecord = ({String exerciseId, String exerciseName, String title, String detail});

class ProgressStatistics {
  const ProgressStatistics({
    required this.workouts,
    required this.sets,
    required this.records,
    this.recordExerciseIds = const {},
    required this.streak,
    required this.latest,
    required this.muscles,
    required this.averages,
  });
  final int workouts, sets, records, streak;
  final Set<String> recordExerciseIds;
  final ProgressRecord? latest;
  final List<ProgressMuscle> muscles;
  final List<double> averages;

  factory ProgressStatistics.fromData(ProgressStatisticsData data) => ProgressStatistics(
    workouts: data.workouts,
    sets: data.sets,
    records: data.records,
    recordExerciseIds: data.recordExerciseIds,
    streak: data.streak,
    latest: data.latest == null ? null : _formatRecord(data.latest!),
    muscles: data.muscles,
    averages: data.averages,
  );

  static ProgressRecord _formatRecord(PersonalRecord record) {
    final name = record.exerciseName ?? 'Exercise';
    final reps = record.repetitions == null ? '' : ' × ${record.repetitions}';
    final previous = record.previous;
    final delta = previous == null ? 'First best' : '+${journalMetricNumber(record.value - previous)} ${record.unit}';
    return (
      exerciseId: record.exerciseId,
      exerciseName: name,
      title: '$name · ${journalMetricNumber(record.value)} ${record.unit}$reps',
      detail: 'Latest: ${journalEditorDate(record.date)} · $delta',
    );
  }
}
