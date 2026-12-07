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
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // StatefulShellRoute keeps the page mounted and enables tickers on the visible branch.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) viewModel.prefetchOtherPeriods();
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => ProgressLayout(
      state: state,
      onChangeWeek: viewModel.changeWeek,
      onMetric: viewModel.openMetric,
      onAllWorkouts: viewModel.openAllWorkouts,
      onHistory: viewModel.openHistory,
      onRefresh: viewModel.refresh,
      onExercises: viewModel.retryExercises,
      onShowAll: viewModel.showAllExercises,
      onOpen: viewModel.openExercise,
    ),
  );
}
