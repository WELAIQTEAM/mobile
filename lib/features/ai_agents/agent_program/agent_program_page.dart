import 'package:fitai/features/ai_agents/agent_program/agent_program_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_view_model.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/ai_agents/presentation/agent_visibility.dart';
import 'package:flutter/material.dart';

class AgentProgramPage extends StatefulWidget with HasInitialParams {
  const AgentProgramPage({super.key, required this.initialParams});
  @override
  final AgentProgramInitialParams initialParams;
  @override
  State<AgentProgramPage> createState() => _AgentProgramPageState();
}

class _AgentProgramPageState extends State<AgentProgramPage>
    with
        ViewModelStateMixinAuto<AgentProgramViewState, AgentProgramViewModel, AgentProgramPage>,
        WidgetsBindingObserver,
        AgentVisibility<AgentProgramPage> {
  @override
  void visibilityChanged(bool visible) => visible ? viewModel.refresh() : viewModel.hide();
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => AgentProgramLayout(
      program: state.program,
      onBack: viewModel.back,
      onAsk: viewModel.ask,
      onWorkout: viewModel.workout,
    ),
  );
}
