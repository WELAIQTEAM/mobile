import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

enum WorkoutExerciseAction { reorder, replace, delete }

Future<WorkoutExerciseAction?> showWorkoutExerciseActions({
  required BuildContext context,
  required WorkoutExercise exercise,
  required bool canReplace,
  bool canReorder = true,
}) {
  final theme = UiKitTheme.of(context);
  final imageUrl = exercise.exercise.imageUrl;
  return showUiKitActionSheet<WorkoutExerciseAction>(
    context: context,
    header: UiKitExerciseItem(
      title: exercise.exercise.name,
      subtitle: 'Выберите действие для упражнения.',
      image: imageUrl == null || imageUrl.isEmpty ? null : CachedNetworkImageProvider(imageUrl),
      titleStyle: theme.text.s24Line32.w700.primary,
      subtitleStyle: theme.text.s14Muted,
      subtitleSpacing: 4,
      crossAxisAlignment: CrossAxisAlignment.end,
      titleMaxLines: 2,
    ),
    actions: [
      UiKitSheetAction(value: WorkoutExerciseAction.reorder, label: 'Изменить порядок упражнений',
        iconAsset: 'assets/uikit/icon_reorder.svg', enabled: canReorder),
      UiKitSheetAction(value: WorkoutExerciseAction.replace, label: 'Заменить упражнение',
        iconAsset: 'assets/uikit/icon_replace.svg', enabled: canReplace),
      const UiKitSheetAction(value: WorkoutExerciseAction.delete, label: 'Удалить упражнение',
        iconAsset: 'assets/uikit/icon_delete_exercise.svg', destructive: true, enabled: false),
    ],
  );
}
