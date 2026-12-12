import 'dart:convert';

import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/presentation/planned_set_format.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_layout.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
import 'package:flutter/material.dart';

const overviewSize = Size(393, 1489);

Map<String, ImageProvider> overviewPhotos(Map<String, dynamic> encoded) =>
    encoded.map((name, bytes) => MapEntry(name, MemoryImage(base64Decode(bytes as String))));

String overviewTargets(List<(num, int)> targets) => overviewSetSummary(overviewExercise(targets));

PlannedExercise overviewExercise(List<(num, int)> targets) => PlannedExercise(
  id: 'row',
  exerciseId: 'exercise',
  position: 0,
  sets: [
    for (final (index, (kg, reps)) in targets.indexed)
      PlannedSet(id: '', position: index, kind: 'working', targetWeightKg: kg, reps: reps),
  ],
);

Widget overviewDesignScene(Map<String, ImageProvider> images) {
  UiKitOverviewExerciseRow exercise(String title, String subtitle, String image, {String? badge}) =>
      UiKitOverviewExerciseRow(
        title: title,
        subtitle: subtitle,
        image: images[image]!,
        badge: badge,
        onActions: () {},
      );

  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: const EdgeInsets.only(top: 44, bottom: 34),
        viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      ),
      child: WorkoutOverviewLayout(
        title: 'Legs & glutes',
        eyebrow: 'Tue · Week 1 · Adaptation',
        chips: const ['50 min', '7 exercises', 'With equipment'],
        description: 'Build lower-body strength and improve muscle tone with this 7-exercise routine.',
        onBack: () {},
        onRefresh: () async {},
        startButton: OverviewStartButton(label: 'Start workout', onPressed: () {}),
        stages: [
          OverviewStage(
            title: 'Warm-up',
            sectionTitle: 'Warm-up',
            summary: '2 min',
            exerciseCount: 1,
            cards: [UiKitExerciseCard(row: exercise('Cat-cow', '1 min × 2 sets', 'cat_cow'))],
          ),
          OverviewStage(
            title: 'Main',
            sectionTitle: 'Main workout',
            summary: '42 min · 5 ex.',
            exerciseCount: 5,
            cards: [
              UiKitOverviewSuperset(
                label: 'Superset 1 · 3 rounds',
                rows: [
                  exercise(
                    'Romanian deadlift',
                    overviewTargets([(72, 10), (72, 10), (72, 10)]),
                    'deadlift',
                    badge: 'A1',
                  ),
                  exercise('Goblet squat', overviewTargets([(60, 10), (68, 10), (72, 8)]), 'goblet', badge: 'A2'),
                ],
              ),
              squatHoldCard(images),
              UiKitOverviewSuperset(
                label: 'Superset 2 · 3 rounds',
                rows: [
                  exercise('Cable kickback', overviewTargets([(15, 12), (15, 12), (15, 12)]), 'kickback', badge: 'B1'),
                  exercise(
                    'Abductor machine',
                    overviewTargets([(60, 15), (60, 12), (60, 10)]),
                    'abductor',
                    badge: 'B2',
                  ),
                ],
              ),
            ],
          ),
          OverviewStage(
            title: 'Cool down',
            sectionTitle: 'Cool down',
            summary: '6 min',
            exerciseCount: 1,
            cards: [UiKitExerciseCard(row: exercise('Stretching', '6 min', 'stretch'))],
          ),
        ],
      ),
    ),
  );
}

UiKitExerciseCard squatHoldCard(Map<String, ImageProvider> images) => UiKitExerciseCard(
  row: UiKitOverviewExerciseRow(
    title: 'Squat hold',
    subtitle: overviewTargets([(40, 12), (50, 10), (55, 10), (60, 8), (65, 6), (70, 5)]),
    image: images['squat_hold']!,
    onActions: () {},
  ),
);
