import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';

class ProgressJsonMapper {
  static double? _number(Object? value) => (value as num?)?.toDouble();
  static ProgressRange _range(Object? data) {
    final json = jsonObject(data);
    return ProgressRange(fromMs: json['from_ms'] as int?, toMs: requiredInt(json, 'to_ms'));
  }

  static ExerciseProgress exercise(Object? data) {
    final json = jsonObject(data);
    final metric = jsonObject(json['metric']);
    final change = json['change'] == null ? null : jsonObject(json['change']);
    return ExerciseProgress(
      id: requiredString(json, 'exercise_id'),
      name: requiredString(json, 'name'),
      imageUrl: json['image_url'] as String?,
      metric: ProgressMetric(type: requiredString(metric, 'type'), unit: requiredString(metric, 'unit')),
      firstValue: _number(json['first_value']),
      lastValue: _number(json['last_value']),
      change: change == null
          ? null
          : ProgressChange(
              absolute: (change['absolute'] as num).toDouble(),
              percent: (change['percent'] as num).toDouble(),
            ),
      chart: List.unmodifiable(
        jsonArray(json['chart']).map((item) {
          final point = jsonObject(item);
          return ProgressPoint(
            workoutId: requiredString(point, 'workout_id'),
            atMs: requiredInt(point, 'at_ms'),
            value: (point['value'] as num).toDouble(),
          );
        }),
      ),
    );
  }

  static ProgressSummary summary(Object? data) {
    final json = jsonObject(data);
    return ProgressSummary(
      range: _range(json['range']),
      totalLiftedKg: (json['total_lifted_kg'] as num).toDouble(),
      changePercent: _number(json['total_lifted_change_percent']),
      chart: List.unmodifiable(
        jsonArray(json['total_lifted_chart']).map((item) {
          final point = jsonObject(item);
          return ProgressInterval(
            fromMs: requiredInt(point, 'from_ms'),
            toMs: requiredInt(point, 'to_ms'),
            valueKg: (point['value_kg'] as num).toDouble(),
          );
        }),
      ),
      best: List.unmodifiable(jsonArray(json['best_progress']).map(exercise)),
    );
  }

  static ProgressPageData<ExerciseProgress> exercises(Object? data) {
    final json = jsonObject(data);
    return ProgressPageData(
      items: List.unmodifiable(jsonArray(json['items']).map(exercise)),
      nextCursor: json['next_cursor'] as String?,
    );
  }

  static ExerciseProgressDetails details(Object? data) {
    final json = jsonObject(data);
    final best = json['personal_best'] == null ? null : jsonObject(json['personal_best']);
    return ExerciseProgressDetails(
      exercise: exercise(data),
      workoutCount: requiredInt(json, 'workout_count'),
      personalBest: best == null
          ? null
          : ProgressBest(
              setId: requiredString(best, 'set_id'),
              workoutId: requiredString(best, 'workout_id'),
              metricValue: _number(best['metric_value']),
              weightKg: _number(best['weight_kg']),
              reps: best['reps'] as int?,
              durationSec: best['duration_sec'] as int?,
              distanceM: _number(best['distance_m']),
            ),
    );
  }

  static ProgressPageData<ProgressSet> sets(Object? data) {
    final json = jsonObject(data);
    return ProgressPageData(
      items: List.unmodifiable(
        jsonArray(json['items']).map((item) {
          final set = jsonObject(item);
          return ProgressSet(
            id: requiredString(set, 'set_id'),
            workoutId: requiredString(set, 'workout_id'),
            workoutTitle: requiredString(set, 'workout_title'),
            workoutStartedAtMs: requiredInt(set, 'workout_started_at_ms'),
            exercisePosition: requiredInt(set, 'exercise_position'),
            setPosition: requiredInt(set, 'set_position'),
            kind: requiredString(set, 'set_kind'),
            weightKg: _number(set['weight_kg']),
            reps: set['reps'] as int?,
            durationSec: set['duration_sec'] as int?,
            distanceM: _number(set['distance_m']),
          );
        }),
      ),
      nextCursor: json['next_cursor'] as String?,
    );
  }
}
