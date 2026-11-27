import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_layout.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:flutter/material.dart';

const exerciseProgressSize = Size(393, 1305);

Widget exerciseProgressScene(ImageProvider photo) {
  const weights = [60.0, 64.0, 66.0, 68.0, 72.0];
  const titles = [
    'First session',
    'Legs & glutes · Intro',
    'Legs & glutes · Week 1',
    'Legs & glutes · Week 2',
    'Legs & glutes · Week 3',
  ];
  final points = [
    for (final (i, weight) in weights.indexed)
      ProgressPoint(
        workoutId: 'workout-$i',
        atMs: DateTime(2026, 10, 23 + i * 7, 12).millisecondsSinceEpoch,
        value: weight,
      ),
  ];
  final state = ExerciseProgressPresentationViewState(
    exerciseName: 'Romanian deadlift',
    muscleLabel: 'Glutes · Hamstrings',
    period: ProgressPeriod.month,
    detailsStatus: const FutureResult.success(null),
    setsStatus: const FutureResult.success(null),
    historyReps: 150,
    skippedByWorkout: const {'workout-4': 1},
    details: ExerciseProgressDetails(
      exercise: ExerciseProgress(
        id: 'deadlift',
        name: 'Romanian deadlift',
        metric: const ProgressMetric(type: 'weight', unit: 'kg'),
        chart: points,
      ),
      workoutCount: 5,
      personalBest: const ProgressBest(setId: '4-0', workoutId: 'workout-4', weightKg: 72, reps: 10),
    ),
    sets: [
      for (final (i, point) in points.indexed)
        for (var j = 0; j < (i == 4 ? 2 : 3); j++)
          ProgressSet(
            id: '$i-$j',
            workoutId: point.workoutId,
            workoutTitle: titles[i],
            workoutStartedAtMs: point.atMs,
            exercisePosition: 0,
            setPosition: j,
            kind: 'working',
            weightKg: point.value,
            reps: i == 1 && j == 2 ? 8 : 10,
          ),
    ],
  );
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 29)),
      child: ExerciseProgressLayout(
        state: state,
        image: photo,
        onBack: () {},
        onSelect: (_) {},
        onRefresh: () async {},
        onDetails: () {},
        onSets: () {},
        onLoadMore: () {},
      ),
    ),
  );
}
