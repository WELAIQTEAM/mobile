import 'package:fitai/features/progress/exercise_progress/exercise_progress_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_view_model.dart';
import 'package:flutter/material.dart';

class ExerciseProgressPage extends StatefulWidget with HasInitialParams {
  const ExerciseProgressPage({super.key, required this.initialParams});
  @override
  final ExerciseProgressInitialParams initialParams;
  @override
  State<ExerciseProgressPage> createState() => _ExerciseProgressPageState();
}

class _ExerciseProgressPageState extends State<ExerciseProgressPage>
    with ViewModelStateMixinAuto<ExerciseProgressViewState, ExerciseProgressViewModel, ExerciseProgressPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => ExerciseProgressLayout(
      state: state,
      onBack: viewModel.navigateBack,
      onSelect: viewModel.selectPeriod,
      onRefresh: viewModel.refresh,
      onLoadMore: viewModel.loadMore,
      onDetails: viewModel.loadDetails,
      onSets: viewModel.loadSets,
    ),
  );
}
