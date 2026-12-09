import 'package:fitai/gen/assets.gen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:flutter/material.dart';

enum WorkoutExerciseAction { reorder, replace, delete }

Future<WorkoutExerciseAction?> showWorkoutExerciseActions({
  required BuildContext context,
  required WorkoutExercise exercise,
  int? supersetNumber,
  bool allowDelete = true,
}) {
  final imageUrl = exercise.exercise.imageUrl;
  final planned = exercise.planned;
  final sets = planned.workingSets;
  final reps = sets.isEmpty ? null : sets.first.minReps;
  final inSuperset = planned.supersetId?.isNotEmpty == true;
  return showUiKitActionSheet<WorkoutExerciseAction>(
    context: context,
    withChevrons: true,
    header: UiKitSheetExerciseHeader(
      imageRadius: 12,
      title: exercise.exercise.name,
      label: inSuperset
          ? [
              supersetNumber == null ? 'Superset' : 'Superset $supersetNumber',
              if (reps != null) '$reps reps',
            ].join(' · ')
          : null,
      image: imageUrl == null || imageUrl.isEmpty ? null : CachedNetworkImageProvider(imageUrl),
    ),
    actions: workoutExerciseSheetActions.where((a) => allowDelete || a.value != WorkoutExerciseAction.delete).toList(),
  );
}

List<UiKitSheetAction<WorkoutExerciseAction>> get workoutExerciseSheetActions => [
  UiKitSheetAction(
    value: WorkoutExerciseAction.reorder,
    label: 'Reorder exercises',
    description: 'Change the order or move within the superset',
    iconAsset: Assets.uikit.iconActionReorder.path,
  ),
  UiKitSheetAction(
    value: WorkoutExerciseAction.replace,
    label: 'Replace exercise',
    description: 'Pick an alternative for the same muscles',
    iconAsset: Assets.uikit.iconActionReplace.path,
  ),
  UiKitSheetAction(
    value: WorkoutExerciseAction.delete,
    label: 'Delete exercise',
    description: 'Remove from this workout',
    iconAsset: Assets.uikit.iconActionDelete.path,
    destructive: true,
  ),
];
