import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_view_model.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_navigator.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';

class ChatGptSetupViewModel extends CoachConnectionViewModel<ChatGptSetupViewState> {
  ChatGptSetupViewModel(ChatGptSetupViewState initialState, this._navigator, AgentSession session)
    : super(initialState, session, _navigator);
  final ChatGptSetupNavigator _navigator;
  final _random = Random();
  Timer? _timer;

  @override
  void visibilityChanged() {
    _timer?.cancel();
    if (active) unawaited(_check(visibilityGeneration));
  }

  Future<void> _check(int generation) async {
    final assistant = state.assistant;
    bool current() => active && visibilityGeneration == generation && state.assistant == assistant;
    final result = await session.refresh(current);
    if (result == null || !current()) return;
    result.doOn(
      success: (agents) {
        if (agents.values.any((agent) => agent.provider == assistant.provider)) continueOnboarding();
      },
      fail: (failure) {
        if (failure.type == LoadConnectedAgentsFailureType.unauthenticated) recoverSession();
      },
    );
    if (current()) _timer = Timer(Duration(milliseconds: 4000 + _random.nextInt(2001)), () => _check(generation));
  }

  Future<void> copyLink() async {
    if (!active) return;
    try {
      await Clipboard.setData(ClipboardData(text: state.connectionLink));
    } on PlatformException {
      if (active) _navigator.showError('Could not copy the connection link.');
    }
  }

  Future<void> openAssistant() async {
    if (!active) return;
    try {
      if (await _navigator.openAssistant(state.assistant, state.connectionLink)) return;
    } on PlatformException {
      // Use the same presentation for an unavailable OS handler.
    }
    if (active) _navigator.showError('Could not open the assistant.');
  }
}
