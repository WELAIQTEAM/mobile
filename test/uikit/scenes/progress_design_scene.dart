import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_layout.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';

const progressSize = Size(393, 1517);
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
    exercises: exercises,
    summaryStatus: const FutureResult.success(null),
    listStatus: const FutureResult.success(null),
    statistics: const ProgressStatistics(
      workouts: 12,
      sets: 186,
      records: 4,
      streak: 3,
      latest: (
        exerciseId: 'deadlift',
        exerciseName: 'Romanian deadlift',
        title: 'Romanian deadlift · 72 kg × 10',
        detail: 'Latest: Fri, 20 Nov · +4 kg',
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
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 47)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProgressLayout(
            state: state,
            imageFor: (e) => photos[e.id],
            onSelect: (_) {},
            onRefresh: () async {},
            onLoadMore: () {},
            onSummary: () {},
            onStatistics: () {},
            onExercises: () {},
            onToggle: () {},
            onOpen: (_, _) {},
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: UiKitBottomNavigation(
              selectedIndex: 2,
              onSelected: (_) {},
              destinations: const [
                UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
                UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
                UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
                UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
