class ProgressRange {
  const ProgressRange({required this.fromMs, required this.toMs});
  final int? fromMs;
  final int toMs;
}

class ProgressMetric {
  const ProgressMetric({required this.type, required this.unit});
  final String type;
  final String unit;
}

class ProgressChange {
  const ProgressChange({required this.absolute, required this.percent});
  final double absolute;
  final double percent;
}

class ProgressPoint {
  const ProgressPoint({required this.workoutId, required this.atMs, required this.value});
  final String workoutId;
  final int atMs;
  final double value;
}

class ProgressInterval {
  const ProgressInterval({required this.fromMs, required this.toMs, required this.valueKg});
  final int fromMs;
  final int toMs;
  final double valueKg;
}

class ExerciseProgress {
  const ExerciseProgress({
    required this.id,
    required this.name,
    required this.metric,
    required this.chart,
    this.imageUrl,
    this.firstValue,
    this.lastValue,
    this.change,
  });
  final String id;
  final String name;
  final String? imageUrl;
  final ProgressMetric metric;
  final double? firstValue;
  final double? lastValue;
  final ProgressChange? change;
  final List<ProgressPoint> chart;
}

class ProgressSummary {
  const ProgressSummary({
    required this.range,
    required this.totalLiftedKg,
    required this.chart,
    required this.best,
    this.changePercent,
  });
  final ProgressRange range;
  final double totalLiftedKg;
  final double? changePercent;
  final List<ProgressInterval> chart;
  final List<ExerciseProgress> best;
}

class ProgressPageData<T> {
  const ProgressPageData({required this.items, this.nextCursor});
  final List<T> items;
  final String? nextCursor;
}

class ProgressSet {
  const ProgressSet({
    required this.id,
    required this.workoutId,
    required this.workoutTitle,
    required this.workoutStartedAtMs,
    required this.exercisePosition,
    required this.setPosition,
    required this.kind,
    this.weightKg,
    this.reps,
    this.durationSec,
    this.distanceM,
  });
  final String id;
  final String workoutId;
  final String workoutTitle;
  final int workoutStartedAtMs;
  final int exercisePosition;
  final int setPosition;
  final String kind;
  final double? weightKg;
  final int? reps;
  final int? durationSec;
  final double? distanceM;
}

class ProgressBest {
  const ProgressBest({
    required this.setId,
    required this.workoutId,
    this.metricValue,
    this.weightKg,
    this.reps,
    this.durationSec,
    this.distanceM,
  });
  final String setId;
  final String workoutId;
  final double? metricValue;
  final double? weightKg;
  final int? reps;
  final int? durationSec;
  final double? distanceM;
}

class ExerciseProgressDetails {
  const ExerciseProgressDetails({required this.exercise, required this.workoutCount, this.personalBest});
  final ExerciseProgress exercise;
  final int workoutCount;
  final ProgressBest? personalBest;
}

/// Tracks only successful requests. Retrying a failed page uses the same cursor.
class ProgressCursor {
  const ProgressCursor._(this.value, this._visited);
  final String value;
  final Set<String> _visited;

  static ProgressCursor? next(ProgressCursor? requested, String? value) {
    if (value == null || value.isEmpty || value == requested?.value || requested?._visited.contains(value) == true) {
      return null;
    }
    final visited = requested == null ? const <String>{} : {...requested._visited, requested.value};
    return ProgressCursor._(value, visited);
  }
}
