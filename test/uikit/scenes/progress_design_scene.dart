import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_page.dart';
import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_layout.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';

const progressSize = Size(393, 2078);
Widget progressDesignScene(Map<String, ImageProvider> photos) {
  const week = Duration.millisecondsPerDay * 7;
  const averages = [11200.0, 11700.0, 12400.0, 12300.0, 13200.0];
  final exercises = [
    for (final (id, name, first, last) in [
      ('deadlift', 'Romanian deadlift', 60.0, 72.0),
      ('goblet', 'Goblet squat', 50.0, 60.0),
      ('abductor', 'Abductor machine', 50.0, 60.0),
      ('kickback', 'Cable kickback', 15.0, 20.0),
      for (final name in [
        'Leg press',
        'Lunge',
        'Hip thrust',
        'Split squat',
        'Leg curl',
        'Calf raise',
        'Step-up',
        'Bridge',
      ])
        (name, name, 20.0, 20.0),
    ])
      ExerciseProgress(
        id: id,
        name: name,
        metric: const ProgressMetric(type: 'weight', unit: 'kg'),
        chart: const [],
        firstValue: first,
        lastValue: last,
        change: ProgressChange(absolute: last - first, percent: 100 * (last - first) / first),
      ),
  ];
  final state = ProgressPresentationViewState(
    period: ProgressPeriod.month,
    week: progressSceneWeek(overview: true),
    program: TrainingProgram(
      id: 'demo',
      title: 'Strength',
      status: 'active',
      durationWeeks: 12,
      currentWeek: 3,
      currentPhase: 1,
      startDate: DateTime(2024, 11, 25),
      phases: const [(title: 'Adaptation', durationWeeks: 4)],
      counts: (total: 36, finished: 8, skipped: 0),
    ),
    exercises: exercises,
    summaryStatus: const FutureResult.success(null),
    listStatus: const FutureResult.success(null),
    statistics: const ProgressStatistics(
      workouts: 12,
      sets: 186,
      records: 6,
      recordExerciseIds: {'deadlift', 'goblet'},
      streak: 3,
      latest: (
        exerciseId: 'deadlift',
        exerciseName: 'Romanian deadlift',
        title: 'Romanian deadlift · 72 kg × 10',
        detail: 'Latest: Tue · +4 kg · Goblet squat +2 kg',
      ),
      muscles: [
        (id: 1, name: 'Glutes', fraction: .42),
        (id: 2, name: 'Hamstrings', fraction: .31),
        (id: 3, name: 'Quads · Calves', fraction: .27),
      ],
      averages: averages,
    ),
    summary: ProgressSummary(
      range: const ProgressRange(fromMs: 0, toMs: 5 * week),
      totalLiftedKg: 13200,
      chart: [
        for (final (i, value) in averages.indexed)
          ProgressInterval(fromMs: i * week, toMs: (i + 1) * week, valueKg: value),
      ],
      best: exercises,
    ),
  );
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 15)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProgressLayout(
            state: state,
            imageFor: (e) => photos[e.id],
            onChangeWeek: (_) {},
            onMetric: (_) {},
            onAllWorkouts: () {},
            onHistory: () {},
            onRefresh: () async {},
            onExercises: () {},
            onShowAll: () {},
            onOpen: (_, _) {},
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: UiKitBottomNavigation(
              selectedIndex: 1,
              onSelected: (_) {},
              destinations: MainNavigationShell.destinations,
            ),
          ),
        ],
      ),
    ),
  );
}

ProgressWeek progressSceneWeek({bool overview = false}) => ProgressWeek(
  start: DateTime(2024, 12, 9),
  today: DateTime(2024, 12, 10),
  dailySets: const [10, 11, 0, 0, 0, 0, 0],
  dailyVolume: const [3000, 3600, 0, 0, 0, 0, 0],
  nextWorkout: 'Thursday’s upper body day covers chest, back and arms.',
  chartHint: 'Chest, back and shoulders are at 0 — Thursday’s Upper body push covers them.',
  previousSets: 19,
  previousVolume: 5900,
  workouts: 2,
  previousMonthCount: 3,
  finishedDays: {DateTime(2024, 12, 9), DateTime(2024, 12, 10)},
  scheduledDays: {
    DateTime(2024, 12, 12),
    if (overview)
      for (final d in [14, 17, 19, 21, 24, 26, 28, 31]) DateTime(2024, 12, d),
  },
  monthTotal: 4,
  monthCounts: const {2: 1, 4: 1, 9: 1, 10: 1},
  muscles: [
    (name: 'Glutes', sets: 11, target: 11, volume: 2900.0, plannedVolume: 3600.0),
    (name: 'Quads', sets: 5, target: 10, volume: 1700.0, plannedVolume: 3000.0),
    if (!overview) (name: 'Abs', sets: 3, target: 6, volume: 600.0, plannedVolume: 900.0),
    (name: 'Hamstrings', sets: 2, target: 8, volume: 1400.0, plannedVolume: 2800.0),
    (name: 'Chest', sets: 0, target: 10, volume: 0.0, plannedVolume: 0.0),
    (name: 'Back', sets: 0, target: 12, volume: 0.0, plannedVolume: 0.0),
    (name: 'Shoulders', sets: 0, target: 8, volume: 0.0, plannedVolume: 0.0),
    (name: 'Biceps', sets: 0, target: 6, volume: 0.0, plannedVolume: 0.0),
    (name: 'Triceps', sets: 0, target: 6, volume: 0.0, plannedVolume: 0.0),
    (name: 'Calves', sets: 0, target: 6, volume: 0.0, plannedVolume: 0.0),
    if (overview) (name: 'Abs', sets: 3, target: 6, volume: 600.0, plannedVolume: 900.0),
  ],
);
Size detailSceneSize(ProgressMeasure m) => Size(393, switch (m) {
  ProgressMeasure.muscles => 856,
  ProgressMeasure.sets => 1076,
  ProgressMeasure.volume => 916,
});
Widget detailDesignScene(ProgressMeasure m) => MediaQuery(
  data: MediaQueryData(size: detailSceneSize(m), padding: const EdgeInsets.only(top: 44, bottom: 34)),
  child: MetricDetailLayout(measure: m, week: progressSceneWeek(), onChange: (_) {}, onRetry: () {}, onBack: () {}),
);
