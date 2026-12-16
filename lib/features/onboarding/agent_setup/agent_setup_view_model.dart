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
  Timer? _timer, _copiedTimer;
  @override
  void onClose() {
    _copiedTimer?.cancel();
    super.onClose();
  }

  @override
  void visibilityChanged() {
    _timer?.cancel();
    if (active && !state.asking) unawaited(_check(visibilityGeneration));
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
        if (state.connectOnly) {
          finish(() => _navigator.connected(assistant));
          return;
        }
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

  Future<void> copyPrompt() async {
    if (!active) return;
    try {
      await Clipboard.setData(ClipboardData(text: state.prompt));
      if (!active) return;
      _copiedTimer?.cancel();
      safeEmit((state as AgentSetupPresentationViewState).copyWith(copied: true));
      _copiedTimer = Timer(
        const Duration(seconds: 7),
        () => safeEmit((state as AgentSetupPresentationViewState).copyWith(copied: false)),
      );
    } on PlatformException {
      if (active) _navigator.showError('Could not copy the prompt.');
    }
  }

  Future<void> openAssistant() async {
    if (!active) return;
    try {
      if (await _navigator.openAssistant(state.assistant, state.prompt)) return;
    } on PlatformException {
      // Use the same presentation for an unavailable OS handler.
    }
    if (active) _navigator.showError('Could not open the assistant.');
  }
}
