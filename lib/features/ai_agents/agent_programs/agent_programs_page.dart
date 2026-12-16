import 'package:fitai/features/ai_agents/agent_programs/agent_programs_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_view_model.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/ai_agents/presentation/agent_visibility.dart';
import 'package:flutter/material.dart';

class AgentProgramsPage extends StatefulWidget with HasInitialParams {
  const AgentProgramsPage({super.key, required this.initialParams});
  @override
  final AgentProgramsInitialParams initialParams;
  @override
  State<AgentProgramsPage> createState() => _AgentProgramsPageState();
}

class _AgentProgramsPageState extends State<AgentProgramsPage>
    with
        ViewModelStateMixinAuto<AgentProgramsViewState, AgentProgramsViewModel, AgentProgramsPage>,
        WidgetsBindingObserver,
        AgentVisibility<AgentProgramsPage> {
  @override
  void visibilityChanged(bool visible) => visible ? viewModel.refresh() : viewModel.hide();
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => AgentProgramsLayout(
      assistant: widget.initialParams.assistant,
      programs: state.programs,
      onBack: viewModel.back,
      onOpen: viewModel.open,
      onCreate: viewModel.create,
    ),
  );
}
