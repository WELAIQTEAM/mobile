import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:flutter/material.dart';

const replacementScenarios = [
  'replacement',
  'selected',
  'search',
  'future',
  'saving',
  'search_selected',
  'empty',
  'loading',
  'error',
  'no_alternatives',
];
Widget replacementScene(Map<String, ImageProvider> photos, String scenario) {
  final searching = scenario.startsWith('search') || scenario == 'empty' || scenario == 'scroll';
  final selected = ['selected', 'future', 'saving', 'search_selected'].contains(scenario);
  final rows = searching
      ? [
          ('Hip thrust', 'Glutes', 'Barbell', 'abductor'),
          ('Hip abduction', 'Glutes', 'Machine', 'abductor'),
          ('Hip circles', 'Hips', 'Bodyweight', scenario == 'scroll' ? 'cat_cow' : 'hip_circles'),
        ]
      : [
          ('Cable pull-through', 'Glutes · Hamstrings', 'Cable', 'kickback'),
          ('Hip thrust', 'Glutes', 'Barbell', 'abductor'),
          ('Hip abduction', 'Glutes', 'Machine', 'abductor'),
          ('Single-leg RDL', 'Glutes · Hamstrings', 'Dumbbell', 'goblet'),
        ];
  final state = WorkoutReplaceExercisePresentationViewState(
    exercise: WorkoutExercise(
      PlannedExercise(
        id: 'row',
        exerciseId: 'old',
        position: 0,
        sets: [for (var i = 0; i < 3; i++) PlannedSet(id: '$i', position: i, kind: 'working', reps: 12)],
      ),
      const Exercise(
        id: 'old',
        name: 'Cable kickback',
        measurementType: 'reps',
        categoryId: 1,
        muscles: [],
        imageUrl: 'kickback',
      ),
    ),
    groupLabel: 'Superset 2 · B1',
    query: scenario == 'empty'
        ? 'xyz'
        : searching
        ? 'hip'
        : '',
    isLoading: scenario == 'loading',
    saveResult: scenario == 'saving' ? const FutureResult.pending() : const FutureResult.empty(),
    hasError: scenario == 'error',
    selectedId: selected ? '0' : null,
    useInFutureWorkouts: scenario == 'future',
    alternatives: [
      if (!['empty', 'no_alternatives', 'loading', 'error'].contains(scenario))
        for (final (i, row) in (scenario == 'scroll' ? [for (var i = 0; i < 20; i++) ...rows] : rows).indexed)
          CatalogExerciseAlternative(
            id: '$i',
            name: row.$1,
            primaryMuscle: row.$2,
            equipment: row.$3,
            imageUrl: row.$4,
            measurementType: 'reps',
            position: i,
          ),
    ],
  );
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: EdgeInsets.only(top: 44, bottom: searching ? 0 : 34),
        viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
        viewInsets: EdgeInsets.only(bottom: searching ? 305 : 0),
      ),
      child: WorkoutReplaceExerciseLayout(
        state: state,
        image: (key) => photos[key],
        onBack: () {},
        onSearch: (_) {},
        onSelect: (_) {},
        onFuture: (_) {},
        onSave: () {},
        onRetry: () {},
      ),
    ),
  );
}
