import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/uikit/components/chart/ui_kit_bar_chart.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

Widget barChartWeekScene() {
  final week = ProgressWeek(
    start: DateTime(2024, 12, 9),
    today: DateTime(2024, 12, 10),
    dailyVolume: const [4200, 2400, 0, 0, 0, 0, 0],
    dailySets: const [8, 4, 0, 0, 0, 0, 0],
    workoutsByDay: {
      0: [
        (start: DateTime(2024, 12, 9, 8), title: 'Legs & glutes', sets: 5, volume: 2400.0),
        (start: DateTime(2024, 12, 9, 18), title: 'Core', sets: 3, volume: 1800.0),
      ],
    },
    muscles: const [],
    previousSets: 0,
    previousVolume: 5900,
    workouts: 3,
    previousMonthCount: 0,
    finishedDays: const {},
    scheduledDays: const {},
    monthCounts: const {},
    monthTotal: 3,
  );
  return Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 361,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [WeekMetricCard(week: week, measure: ProgressMeasure.volume)],
      ),
    ),
  );
}

Widget barChartHistoryScene() {
  const weights = [36, 38, 40, 40, 42, 44, 46, 48, 50, 52, 52, 54, 54, 56, 58, 60, 64, 66, 68, 72];
  final dates = [for (var i = 0; i < weights.length; i++) DateTime(2025, 7, 10 + 7 * i)];
  return Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 361,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeekCard(
            child: Builder(
              builder: (context) {
                final t = UiKitTheme.of(context);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top weight per session', style: t.type.bodySmall.secondary),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: '72 KG × 10',
                        style: t.type.h4.main,
                        children: [
                          const WidgetSpan(child: SizedBox(width: 8)),
                          uiKitChartChangeSpan('▲ 4 kg vs previous', t.type.bodySmall.accent),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    UiKitBarChart(
                      weightScale: true,
                      points: [
                        for (final (i, date) in dates.indexed)
                          UiKitBarPoint(
                            label: '${date.day}\n${progressMonths[date.month - 1]}',
                            date: 'Thu, ${progressMonths[date.month - 1]} ${date.day}',
                            value: weights[i].toDouble(),
                            valueLabel: '${weights[i]} kg × 10',
                            changeLabel: i == 0 ? null : '▲ ${weights[i] - weights[i - 1]} kg',
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
