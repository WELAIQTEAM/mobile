import 'package:fitai/features/ai_agents/ai_agents/ai_agents_initial_params.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_view_model.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/ai_agents/presentation/agent_visibility.dart';
import 'package:flutter/material.dart';

class AiAgentsPage extends StatefulWidget with HasInitialParams {
  const AiAgentsPage({super.key, required this.initialParams});
  @override
  final AiAgentsInitialParams initialParams;
  @override
  State<AiAgentsPage> createState() => _AiAgentsPageState();
}

class _AiAgentsPageState extends State<AiAgentsPage>
    with
        ViewModelStateMixinAuto<AiAgentsViewState, AiAgentsViewModel, AiAgentsPage>,
        WidgetsBindingObserver,
        AgentVisibility<AiAgentsPage> {
  @override
  void visibilityChanged(bool visible) => visible ? viewModel.refresh() : viewModel.hide();
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => AiAgentsLayout(agents: state.agents, onSelect: viewModel.select),
  );
}
