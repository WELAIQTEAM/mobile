import 'dart:math' as math;
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/uikit/components/chart/ui_kit_bar_chart.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// The details response supplies the scale for the entire history. Set pages
/// reveal the corresponding sessions and supply reps for the top weight.
class ExerciseHistorySeries {
  ExerciseHistorySeries(ExerciseProgress exercise, List<ProgressSet> sets, {required bool complete}) {
    final all = [...exercise.chart]..sort((a, b) => a.atMs.compareTo(b.atMs));
    total = all.length;
    unit = exercise.metric.unit;
    weighted = unit == 'kg';
    final loaded = <String>{};
    final reps = <(String, num), int>{};
    for (final s in sets) {
      loaded.add(s.workoutId);
      if (s.weightKg != null && s.reps != null) {
        final key = (s.workoutId, s.weightKg!);
        reps[key] = math.max(reps[key] ?? 0, s.reps!);
      }
    }
    minimum = all.where((p) => p.value > 0).fold<double?>(null, (v, p) => v == null ? p.value : math.min(v, p.value));
    maximum = all.fold<double>(0, (v, p) => math.max(v, p.value));
    changeSinceStart = all.length < 2 ? null : all.last.value - all.first.value;
    final visible = <UiKitBarPoint>[];
    for (final (i, p) in all.indexed) {
      if (!complete && !loaded.contains(p.workoutId) && i != all.length - 1) continue;
      final date = DateTime.fromMillisecondsSinceEpoch(p.atMs);
      final month = progressMonths[date.month - 1];
      final count = weighted ? reps[(p.workoutId, p.value)] : null;
      final change = i == 0 ? null : p.value - all[i - 1].value;
      visible.add(
        UiKitBarPoint(
          label: '${date.day}\n$month',
          date: '${progressDays[date.weekday - 1]}, $month ${date.day}',
          value: p.value,
          valueLabel: '${journalMetricNumber(p.value)} $unit${count == null ? '' : ' × $count'}',
          changeLabel: change == null
              ? null
              : '${change > 0
                    ? '▲ '
                    : change < 0
                    ? '▼ '
                    : ''}${journalMetricNumber(change.abs())} $unit',
        ),
      );
    }
    points = List.unmodifiable(visible);
  }
  late final int total;
  late final bool weighted;
  late final String unit;
  late final double? minimum, changeSinceStart;
  late final double maximum;
  late final List<UiKitBarPoint> points;
}

class ExerciseHistoryChart extends StatelessWidget {
  const ExerciseHistoryChart({super.key, required this.series, this.loadOlder});
  final ExerciseHistorySeries series;
  final Future<void> Function()? loadOlder;

  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final latest = series.points.last;
    return WeekCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            series.weighted ? 'Top weight per session' : 'Best ${series.unit} per session',
            style: t.type.bodySmall.secondary,
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              text: latest.valueLabel.toUpperCase(),
              style: t.type.h4.main,
              children: [
                const WidgetSpan(child: SizedBox(width: 8)),
                if (latest.changeLabel case final change?)
                  uiKitChartChangeSpan('$change vs previous', t.type.bodySmall.accent)
                else
                  TextSpan(text: 'First session', style: t.type.bodySmall.accent),
              ],
            ),
          ),
          const SizedBox(height: 12),
          UiKitBarChart(
            points: series.points,
            sessionLayout: true,
            totalCount: series.total,
            weightScale: series.weighted,
            historyMinimum: series.minimum,
            historyMaximum: series.maximum,
            paginationEnabled: true,
            onLoadOlder: loadOlder,
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Exercise session history')
Widget exerciseHistoryChartPreview() => Material(
  child: ExerciseHistoryChart(
    series: ExerciseHistorySeries(
      const ExerciseProgress(
        id: 'demo',
        name: 'Squat',
        metric: ProgressMetric(type: 'weight', unit: 'kg'),
        chart: [
          ProgressPoint(workoutId: '1', atMs: 0, value: 60),
          ProgressPoint(workoutId: '2', atMs: 86400000, value: 72),
        ],
      ),
      const [],
      complete: true,
    ),
  ),
);
