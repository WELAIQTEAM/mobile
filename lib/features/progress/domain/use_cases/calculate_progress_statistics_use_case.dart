import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/progress/domain/model/muscle_volume.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';
import 'package:fitai/features/progress/domain/model/workout_records.dart';

class CalculateProgressStatisticsUseCase {
  const CalculateProgressStatisticsUseCase();

  ProgressStatisticsData allTime(List<WorkoutHistory> history, DateTime end) => _calculate(
    (history: history, muscles: const []),
    ProgressRange(fromMs: null, toMs: end.millisecondsSinceEpoch),
    const [],
  );

  ProgressStatisticsData execute(StatisticsSource source, ProgressSummary summary) =>
      _calculate(source, summary.range, summary.chart);

  ProgressStatisticsData _calculate(
    StatisticsSource source,
    ProgressRange range,
    List<ProgressInterval> chart,
  ) {
    final ordered = [...source.history]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    var workouts = 0, sets = 0, records = 0;
    final best = WorkoutRecords();
    final weeks = <DateTime>{};
    final loads = MuscleVolume();
    final counts = List<int>.filled(chart.length, 0);
    final recordExerciseIds = <String>{};
    PersonalRecord? latest;
    double totalVolume = 0;
    DateTime monday(DateTime time) {
      final local = time.toLocal();
      return DateTime.utc(local.year, local.month, local.day - local.weekday + 1);
    }

    for (final w in ordered) {
      final ms = w.startedAt.millisecondsSinceEpoch;
      if (ms > range.toMs) break;
      weeks.add(monday(w.startedAt));
      final personalRecords = best.add(w);
      if (ms < (range.fromMs ?? 0)) continue;
      workouts++;
      final bucket = chart.lastIndexWhere((b) => ms >= b.fromMs);
      if (bucket >= 0) counts[bucket]++;
      for (final exercise in w.exercises) {
        final totals = performedTotals(exercise);
        loads.add(exercise.muscles, totals.kg);
        sets += totals.performed;
        totalVolume += totals.kg;
      }
      for (final record in personalRecords) {
        records++;
        recordExerciseIds.add(record.exerciseId);
        latest = record;
      }
    }
    var week = monday(DateTime.fromMillisecondsSinceEpoch(range.toMs)), streak = 0;
    if (!weeks.contains(week)) week = week.subtract(const Duration(days: 7));
    while (weeks.contains(week)) {
      streak++;
      week = week.subtract(const Duration(days: 7));
    }
    final muscles = [
      for (final m in source.muscles)
        if (loads[m.id] case final kg?) (id: m.id, name: m.name, fraction: kg / totalVolume),
    ]..sort((a, b) => b.fraction.compareTo(a.fraction));
    return (
      workouts: workouts,
      sets: sets,
      records: records,
      recordExerciseIds: Set<String>.unmodifiable(recordExerciseIds),
      streak: streak,
      latest: latest,
      muscles: List<ProgressMuscle>.unmodifiable(muscles),
      averages: List<double>.unmodifiable([
        for (final (i, b) in chart.indexed) counts[i] == 0 ? 0.0 : b.valueKg / counts[i],
      ]),
    );
  }
}
