import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_layout.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:flutter/material.dart';

const reorderSize = Size(393, 1016);
const reorderViewportSize = Size(393, 852);

WorkoutReorderPresentationViewState reorderDesignState({bool previouslyEdited = false}) {
  WorkoutExercise exercise(
    String id,
    String name, {
    String kind = 'working',
    String? superset,
    int sets = 1,
    int? reps,
    int? seconds,
    int? kg,
  }) => WorkoutExercise(
    PlannedExercise(
      id: id,
      exerciseId: id,
      position: 0,
      supersetId: superset,
      sets: List.generate(
        sets,
        (i) => PlannedSet(
          id: '$id-$i',
          position: i,
          kind: kind,
          minReps: reps,
          targetDurationSec: seconds,
          targetWeightKg: kg,
        ),
      ),
    ),
    Exercise(id: id, name: name, measurementType: '', categoryId: 0, muscles: const []),
  );
  final exercises = [
    exercise('cat_cow', 'Cat-cow', kind: 'warmup', sets: 2, seconds: 60),
    exercise('deadlift', 'Romanian deadlift', superset: 'A', sets: 3, reps: 10, kg: 72),
    exercise('goblet', 'Goblet squat', superset: 'A', sets: 3, reps: 10, kg: 72),
    exercise('squat_hold', 'Squat hold', reps: 15),
    exercise('kickback', 'Cable kickback', superset: 'B', sets: 3, reps: 10, kg: 72),
    exercise('abductor', 'Abductor machine', superset: 'B', sets: 3, reps: 10, kg: 60),
    exercise('stretch', 'Stretching', kind: 'cooldown', seconds: 360),
  ];
  final initial = WorkoutReorderPresentationViewState.initial(WorkoutReorderInitialParams(exercises: exercises));
  return previouslyEdited
      ? WorkoutReorderPresentationViewState(
          groups: initial.groups,
          originalIds: [...initial.originalIds]..setRange(1, 3, initial.originalIds.sublist(1, 3).reversed),
          saveResult: initial.saveResult,
        )
      : initial;
}

Widget reorderDesignScene(
  Map<String, ImageProvider> photos, {
  bool previouslyEdited = false,
  WorkoutReorderViewState? state,
  ReorderCallback? onReorder,
  void Function(int, int, int)? onMoveWithinSuperset,
  void Function(int, int)? split,
  VoidCallback? undo,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      padding: const EdgeInsets.only(top: 44, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
    ),
    child: WorkoutReorderLayout(
      title: 'Legs & glutes',
      state: state ?? reorderDesignState(previouslyEdited: previouslyEdited),
      onSplit: split,
      onUndo: undo,
      imageFor: (item) => photos[item.exercise.id],
      onBack: () {},
      onSave: () {},
      onReorder: onReorder ?? (_, _) {},
      onMoveWithinSuperset: onMoveWithinSuperset ?? (_, _, _) {},
    ),
  ),
);
