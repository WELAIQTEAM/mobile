import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_layout.dart';
import 'package:flutter/material.dart';

class WorkoutReorderPage extends StatefulWidget with HasInitialParams {
  const WorkoutReorderPage({super.key, required this.initialParams});
  @override
  final WorkoutReorderInitialParams initialParams;
  @override
  State<WorkoutReorderPage> createState() => _WorkoutReorderPageState();
}

class _WorkoutReorderPageState extends State<WorkoutReorderPage>
    with ViewModelStateMixinAuto<WorkoutReorderViewState, WorkoutReorderViewModel, WorkoutReorderPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => WorkoutReorderLayout(
      title: widget.initialParams.workoutTitle,
      state: state,
      onBack: viewModel.onTapClose,
      onSave: viewModel.save,
      onSplit: viewModel.splitSuperset,
      onUndo: viewModel.undoSplit,
      onReorder: viewModel.reorder,
      onMoveWithinSuperset: viewModel.moveWithinSuperset,
    ),
  );
}
