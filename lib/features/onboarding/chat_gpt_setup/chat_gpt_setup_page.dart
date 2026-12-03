import 'package:fitai/features/onboarding/agents/coach_visibility.dart';
import 'package:flutter/material.dart';

import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_initial_params.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_view_model.dart';

class ChatGptSetupPage extends StatefulWidget with HasInitialParams {
  const ChatGptSetupPage({super.key, required this.initialParams});

  @override
  final ChatGptSetupInitialParams initialParams;

  @override
  State<ChatGptSetupPage> createState() => _ChatGptSetupPageState();
}

class _ChatGptSetupPageState extends State<ChatGptSetupPage>
    with
        WidgetsBindingObserver,
        ViewModelStateMixinAuto<ChatGptSetupViewState, ChatGptSetupViewModel, ChatGptSetupPage>,
        CoachVisibility<ChatGptSetupPage> {
  @override
  void setCoachVisible(bool visible) => viewModel.setVisible(visible);
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => ChatGptSetupLayout(
      connectionLink: state.connectionLink,
      onCopy: viewModel.copyLink,
      assistant: state.assistant,
      onOpen: viewModel.openAssistant,
      onBack: viewModel.back,
    ),
  );
}
