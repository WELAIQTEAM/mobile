import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:flutter/material.dart';

import 'overview_design_scene.dart';

const exerciseActionsSize = Size(393, 852);

class ExerciseActionsScene extends StatelessWidget {
  const ExerciseActionsScene(this.photos, {super.key, this.onSelected});
  final Map<String, ImageProvider> photos;
  final ValueChanged<WorkoutExerciseAction?>? onSelected;

  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (_) => MaterialPageRoute<void>(
      builder: (_) => _OpenExerciseMenu(photos, onSelected),
    ),
  );
}

class _OpenExerciseMenu extends StatefulWidget {
  const _OpenExerciseMenu(this.photos, this.onSelected);
  final Map<String, ImageProvider> photos;
  final ValueChanged<WorkoutExerciseAction?>? onSelected;

  @override
  State<_OpenExerciseMenu> createState() => _OpenExerciseMenuState();
}

class _OpenExerciseMenuState extends State<_OpenExerciseMenu> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final result = await showUiKitActionSheet<WorkoutExerciseAction>(
        context: context,
        withChevrons: true,
        header: UiKitSheetExerciseHeader(
          imageRadius: 12,
          title: 'Cable kickback',
          label: 'Superset 2 · 12 reps / leg',
          image: widget.photos['kickback'],
        ),
        actions: workoutExerciseSheetActions,
      );
      if (mounted) widget.onSelected?.call(result);
    });
  }

  @override
  Widget build(BuildContext context) => overviewDesignScene(widget.photos);
}
