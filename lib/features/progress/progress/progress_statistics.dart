import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

typedef ProgressMuscle = ({int id, String name, double fraction});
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

  factory ProgressStatistics.fromHistory(
    List<WorkoutHistory> history,
    List<CatalogMuscle> catalog,
    ProgressSummary summary,
  ) => ProgressStatistics._inRange(history, catalog, summary.range, summary.chart);

  static int allTimeRecords(List<WorkoutHistory> history, DateTime end) => allTime(history, end).records;

  static ProgressStatistics allTime(List<WorkoutHistory> history, DateTime end) => ProgressStatistics._inRange(
    history,
    const [],
    ProgressRange(fromMs: null, toMs: end.millisecondsSinceEpoch),
    const [],
  );

  factory ProgressStatistics._inRange(
    List<WorkoutHistory> history,
    List<CatalogMuscle> catalog,
    ProgressRange range,
    List<ProgressInterval> chart,
  ) {
    final ordered = [...history]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    var workouts = 0, sets = 0, records = 0;
    final best = <({String id, String unit}), num>{};
    final weeks = <DateTime>{};
    final loads = <int, double>{};
    final counts = List<int>.filled(chart.length, 0);
    final recordExerciseIds = <String>{};
    ProgressRecord? latest;
    double totalVolume = 0;
    DateTime monday(DateTime time) {
      final local = time.toLocal();
      return DateTime.utc(local.year, local.month, local.day - local.weekday + 1);
    }

    for (final w in ordered) {
      final ms = w.startedAt.millisecondsSinceEpoch;
      if (ms > range.toMs) break;
      final inRange = ms >= (range.fromMs ?? 0);
      weeks.add(monday(w.startedAt));
      if (inRange) {
        workouts++;
        final bucket = chart.lastIndexWhere((b) => ms >= b.fromMs);
        if (bucket >= 0) counts[bucket]++;
      }
      for (final e in w.exercises) {
        double exerciseVolume = 0;
        for (final s in e.sets) {
          if (s.outcome != WorkoutSetOutcome.performed) continue;
          if (inRange) {
            sets++;
            exerciseVolume += (s.weightKg ?? 0) * (s.repetitions ?? 0);
          }
        }
        totalVolume += exerciseVolume;
        final sum = e.muscles.fold<num>(0, (v, m) => v + (m.displayPercentage > 0 ? m.displayPercentage : 0));
        if (sum > 0 && exerciseVolume > 0) {
          for (final m in e.muscles.where((m) => m.displayPercentage > 0)) {
            loads.update(
              m.muscleId,
              (v) => v + exerciseVolume * m.displayPercentage / sum,
              ifAbsent: () => exerciseVolume * m.displayPercentage / sum,
            );
          }
        }
      }
      for (final record in recordsForWorkout(w, best)) {
        if (inRange) {
          records++;
          recordExerciseIds.add(record.exerciseId);
          latest = record;
        }
      }
    }
    var week = monday(DateTime.fromMillisecondsSinceEpoch(range.toMs)), streak = 0;
    if (!weeks.contains(week)) week = week.subtract(const Duration(days: 7));
    while (weeks.contains(week)) {
      streak++;
      week = week.subtract(const Duration(days: 7));
    }
    final muscles = [
      for (final m in catalog)
        if (loads.containsKey(m.id)) (id: m.id, name: m.name, fraction: loads[m.id]! / totalVolume),
    ]..sort((a, b) => b.fraction.compareTo(a.fraction));
    return ProgressStatistics(
      workouts: workouts,
      sets: sets,
      records: records,
      recordExerciseIds: Set.unmodifiable(recordExerciseIds),
      streak: streak,
      latest: latest,
      muscles: muscles,
      averages: [for (final (i, b) in chart.indexed) counts[i] == 0 ? 0 : b.valueKg / counts[i]],
    );
  }
}

// Both the progress summary and monthly history count one best per exercise and metric per workout.
Iterable<ProgressRecord> recordsForWorkout(WorkoutHistory w, Map<({String id, String unit}), num> best) sync* {
  final sessionBests = <({String id, String unit}), ({num value, String name, String display})>{};
  for (final e in w.exercises) {
    for (final s in e.sets) {
      if (s.outcome != WorkoutSetOutcome.performed) continue;
      final metric = s.weightKg != null
          ? (s.weightKg!, 'kg')
          : s.distanceM != null
          ? (s.distanceM!, 'm')
          : s.durationSec != null
          ? (s.durationSec!, 's')
          : (s.repetitions ?? 0, 'reps');
      final id = e.exerciseId;
      if (id == null || metric.$1 <= 0) continue;
      final key = (id: id, unit: metric.$2);
      if (metric.$1 <= (sessionBests[key]?.value ?? 0)) continue;
      final reps = metric.$2 == 'kg' && s.repetitions != null ? ' × ${s.repetitions}' : '';
      sessionBests[key] = (
        value: metric.$1,
        name: e.name ?? 'Exercise',
        display: '${journalMetricNumber(metric.$1)} ${metric.$2}$reps',
      );
    }
  }
  for (final entry in sessionBests.entries) {
    final prior = best[entry.key], v = entry.value;
    if (prior != null && v.value <= prior) continue;
    best[entry.key] = v.value;
    final delta = prior == null ? 'First best' : '+${journalMetricNumber(v.value - prior)} ${entry.key.unit}';
    yield (
      exerciseId: entry.key.id,
      exerciseName: v.name,
      title: '${v.name} · ${v.display}',
      detail: 'Latest: ${journalEditorDate(w.startedAt)} · $delta',
    );
  }
}
