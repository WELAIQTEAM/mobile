import 'package:fitai/features/progress/all_exercises/all_exercises_page.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:flutter/material.dart';

const allExercisesSize = Size(393, 980);
Widget allExercisesScene(Map<String, ImageProvider> photos) {
  final items = [
    for (final (name, start, end, unit) in [
      ('Romanian deadlift', 60.0, 72.0, 'kg'),
      ('Goblet squat', 50.0, 60.0, 'kg'),
      ('Abductor machine', 50.0, 60.0, 'kg'),
      ('Cable kickback', 15.0, 20.0, 'kg'),
      ('Hip thrust', 40.0, 50.0, 'kg'),
      ('Leg press', 80.0, 90.0, 'kg'),
      ('Walking lunge', 10.0, 14.0, 'kg'),
      ('Leg curl', 25.0, 27.5, 'kg'),
      ('Plank', 30.0, 45.0, 's'),
      ('Step-up', 8.0, 8.0, 'kg'),
    ])
      ExerciseProgress(
        id: name,
        name: name,
        metric: ProgressMetric(type: unit == 's' ? 'duration' : 'weight', unit: unit),
        chart: const [],
        firstValue: start,
        lastValue: end,
        change: ProgressChange(absolute: end - start, percent: 100 * (end - start) / start),
      ),
  ];
  return MediaQuery(
    data: const MediaQueryData(size: allExercisesSize, padding: EdgeInsets.only(top: 44, bottom: 34)),
    child: AllExercisesLayout(
      state: AllExercisesPresentationViewState(
        items: items,
        recordExerciseIds: const {'Romanian deadlift', 'Goblet squat'},
        loaded: true,
      ),
      onSort: (_) {},
      onOpen: (_) {},
      onBack: () {},
      onRetry: () {},
      imageFor: (e) =>
          photos[switch (e.name) {
            'Romanian deadlift' => 'deadlift',
            'Goblet squat' => 'goblet',
            'Abductor machine' => 'abductor',
            _ => 'kickback',
          }],
    ),
  );
}
