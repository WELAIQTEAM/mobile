import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_view.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:flutter/material.dart';

class WorkoutPage extends StatefulWidget with HasInitialParams {
  const WorkoutPage({super.key, required this.initialParams});
  @override
  final WorkoutInitialParams initialParams;
  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage>
    with ViewModelStateMixinAuto<WorkoutViewState, WorkoutViewModel, WorkoutPage> {
  final _setsModels = <String, ExerciseSetsViewModel>{};

  ExerciseSetsViewModel _setsForExercise(String id) => _setsModels.putIfAbsent(
    id,
    () => getIt<ExerciseSetsViewModel>(param1: id, param2: viewModel)..initialize(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) getIt<ExerciseVideoWarmup>().clear();
    });
  }

  @override
  void dispose() {
    for (final model in _setsModels.values) {
      model.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => stateObserver(
    buildWhen: (previous, current) =>
        previous.showsList != current.showsList || (current.showsList && workoutContentChanged(previous, current)),
    builder: (context, state) {
      if (!state.showsList) {
        return WorkoutVideoView(viewModel: viewModel, setsForExercise: _setsForExercise);
      }
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) viewModel.returnToWorkoutDetails();
        },
        child: _buildList(context, state),
      );
    },
  );

  Widget _buildList(BuildContext context, WorkoutViewState state) {
    return WorkoutListView(
      state: state,
      viewModel: viewModel,
      onOpenExercise: viewModel.openExerciseVideo,
      setsForExercise: _setsForExercise,
    );
  }
}
