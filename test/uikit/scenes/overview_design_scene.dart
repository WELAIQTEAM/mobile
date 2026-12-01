import 'dart:convert';
import 'package:fitai/features/workouts/workout_overview/workout_overview_layout.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
import 'package:flutter/material.dart';

const overviewSize = Size(393, 1489);

Map<String, ImageProvider> overviewPhotos(Map<String, dynamic> encoded) =>
    encoded.map((name, bytes) => MapEntry(name, MemoryImage(base64Decode(bytes as String))));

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
                  exercise('Romanian deadlift', '72 kg × 10 reps', 'deadlift', badge: 'A1'),
                  exercise('Goblet squat', '72 kg × 10 reps', 'goblet', badge: 'A2'),
                ],
              ),
              UiKitExerciseCard(row: exercise('Squat hold', '15 reps', 'squat_hold')),
              UiKitOverviewSuperset(
                label: 'Superset 2 · 3 rounds',
                rows: [
                  exercise('Cable kickback', '72 kg × 10 reps', 'kickback', badge: 'B1'),
                  exercise('Abductor machine', '60 kg × 10 reps', 'abductor', badge: 'B2'),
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
