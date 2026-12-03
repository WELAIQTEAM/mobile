import 'package:fitai/features/onboarding/agents/coach_visibility.dart';
import 'package:flutter/material.dart';

import 'package:fitai/features/onboarding/coach_selection/coach_selection_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_presentation_view_state.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_view_model.dart';

class CoachSelectionPage extends StatefulWidget with HasInitialParams {
  const CoachSelectionPage({super.key, required this.initialParams});

  @override
  final CoachSelectionInitialParams initialParams;

  @override
  State<CoachSelectionPage> createState() => _CoachSelectionPageState();
}

class _CoachSelectionPageState extends State<CoachSelectionPage>
    with
        WidgetsBindingObserver,
        ViewModelStateMixinAuto<CoachSelectionViewState, CoachSelectionViewModel, CoachSelectionPage>,
        CoachVisibility<CoachSelectionPage> {
  @override
  void setCoachVisible(bool visible) => viewModel.setVisible(visible);
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => CoachSelectionLayout(
      assistant: state.assistant,
      onSelect: viewModel.select,
      onConnect: viewModel.connect,
      onSkip: viewModel.continueOnboarding,
      onBack: viewModel.back,
    ),
  );
}
