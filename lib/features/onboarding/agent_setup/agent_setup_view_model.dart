import 'package:fitai/features/home/domain/model/failures/check_active_program_failure.dart';
import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/jitter.dart';
import 'package:flutter/services.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_view_model.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_navigator.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';

class AgentSetupViewModel extends CoachConnectionViewModel<AgentSetupViewState> {
  AgentSetupViewModel(
    AgentSetupViewState initialState,
    this._navigator,
    AgentSession session,
    this._hasActiveProgramWithWorkouts,
  ) : super(initialState, session, _navigator);
  final AgentSetupNavigator _navigator;
  final Future<Either<CheckActiveProgramFailure, bool>> Function() _hasActiveProgramWithWorkouts;
  Timer? _timer;

  @override
  void visibilityChanged() {
    _timer?.cancel();
    if (active) unawaited(_check(visibilityGeneration));
  }

  Future<void> _check(int generation) async {
    final assistant = state.assistant;
    bool current() => active && visibilityGeneration == generation && state.assistant == assistant;
    if (state.status == AgentSetupStatus.waitingForAgent) {
      if (!session.hasProvider(assistant.provider)) {
        final result = await session.refresh(current);
        if (result == null || !current()) return;
        if (result.getFailure()?.type == LoadConnectedAgentsFailureType.unauthenticated) {
          recoverSession();
          return;
        }
      }
      if (session.hasProvider(assistant.provider)) {
        safeEmit((state as AgentSetupPresentationViewState).copyWith(status: AgentSetupStatus.waitingForProgram));
      }
    }
    if (current() && state.status == AgentSetupStatus.waitingForProgram) {
      final result = await _hasActiveProgramWithWorkouts();
      if (!current()) return;
      if (result.getSuccess() == true) {
        finish(_navigator.openHome);
        return;
      }
    }
    if (current()) {
      _timer = Timer(withJitter(const Duration(seconds: 10), fraction: .3), () => _check(generation));
    }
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
