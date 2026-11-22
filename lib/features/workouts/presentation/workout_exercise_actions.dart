import 'package:fitai/gen/assets.gen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

enum WorkoutExerciseAction { reorder, replace, delete }

Future<WorkoutExerciseAction?> showWorkoutExerciseActions({
  required BuildContext context,
  required WorkoutExercise exercise,
}) {
  final theme = UiKitTheme.of(context);
  final imageUrl = exercise.exercise.imageUrl;
  final inSuperset = exercise.planned.supersetId?.isNotEmpty == true;
  return showUiKitActionSheet<WorkoutExerciseAction>(
    context: context,
    header: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox.square(
            dimension: 64,
            child: imageUrl == null || imageUrl.isEmpty
                ? ColoredBox(
                    color: theme.surface,
                    child: Icon(Icons.fitness_center, color: theme.textSecondary),
                  )
                : CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => ColoredBox(
                      color: theme.surface,
                      child: Icon(Icons.fitness_center, color: theme.textSecondary),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (inSuperset) ...[
                Text('SUPERSET', style: theme.text.s10.w600.accent.copyWith(fontSize: 11, letterSpacing: .66)),
                const SizedBox(height: 4),
              ],
              Text(
                exercise.exercise.name.toUpperCase(),
                style: theme.text.s28.w700.primary.copyWith(
                  fontFamily: 'BarlowCondensed',
                  fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                  fontWeight: FontWeight.w800,
                  fontSize: 30,
                  height: 1,
                  letterSpacing: .3,
                ),
              ),
              const SizedBox(height: 4),
              Text('Choose an action for this exercise.', style: theme.text.s13.w400.secondary.copyWith(height: 1.25)),
            ],
          ),
        ),
      ],
    ),
    actions: [
      UiKitSheetAction(
        value: WorkoutExerciseAction.reorder,
        label: 'Reorder exercises',
        description: 'Change the order or move within the superset',
        iconAsset: Assets.uikit.iconReorder.path,
      ),
      UiKitSheetAction(
        value: WorkoutExerciseAction.replace,
        label: 'Replace exercise',
        description: 'Pick an alternative for the same muscles',
        iconAsset: Assets.uikit.iconReplace.path,
      ),
      UiKitSheetAction(
        value: WorkoutExerciseAction.delete,
        label: 'Delete exercise',
        description: 'Remove from this workout',
        iconAsset: Assets.uikit.iconDeleteExercise.path,
        destructive: true,
      ),
    ],
  );
}
