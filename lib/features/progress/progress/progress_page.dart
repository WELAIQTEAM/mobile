import 'package:fitai/features/progress/progress/progress_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
import 'package:flutter/material.dart';

class ProgressPage extends StatefulWidget with HasInitialParams {
  const ProgressPage({super.key, required this.initialParams});
  @override
  final ProgressInitialParams initialParams;
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage>
    with ViewModelStateMixinAuto<ProgressViewState, ProgressViewModel, ProgressPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => ProgressLayout(
      state: state,
      onSelect: viewModel.selectPeriod,
      onRefresh: viewModel.refresh,
      onLoadMore: viewModel.loadMore,
      onSummary: viewModel.loadSummary,
      onStatistics: viewModel.loadStatistics,
      onExercises: viewModel.loadExercises,
      onToggle: viewModel.toggleExercises,
      onOpen: viewModel.openExercise,
    ),
  );
}
