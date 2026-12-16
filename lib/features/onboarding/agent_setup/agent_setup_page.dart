import 'package:fitai/features/onboarding/agents/coach_visibility.dart';
import 'package:flutter/material.dart';

import 'package:fitai/features/onboarding/agent_setup/agent_setup_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_view_model.dart';

class AgentSetupPage extends StatefulWidget with HasInitialParams {
  const AgentSetupPage({super.key, required this.initialParams});

  @override
  final AgentSetupInitialParams initialParams;

  @override
  State<AgentSetupPage> createState() => _AgentSetupPageState();
}

class _AgentSetupPageState extends State<AgentSetupPage>
    with
        WidgetsBindingObserver,
        ViewModelStateMixinAuto<AgentSetupViewState, AgentSetupViewModel, AgentSetupPage>,
        CoachVisibility<AgentSetupPage> {
  @override
  void setCoachVisible(bool visible) => viewModel.setVisible(visible);
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => AgentSetupLayout(
      prompt: state.prompt,
      copied: state.copied,
      asking: state.asking,
      connectOnly: state.connectOnly,
      onCopy: viewModel.copyPrompt,
      assistant: state.assistant,
      status: state.status,
      onOpen: viewModel.openAssistant,
      onBack: viewModel.back,
    ),
  );
}
