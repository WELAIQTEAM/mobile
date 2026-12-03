import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_view_model.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_navigator.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_presentation_view_state.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';

class CoachSelectionViewModel extends CoachConnectionViewModel<CoachSelectionViewState> {
  CoachSelectionViewModel(CoachSelectionViewState initialState, this._navigator, AgentSession session)
    : super(initialState, session, _navigator);
  final CoachSelectionNavigator _navigator;
  Future<void>? _initialLoad;
  bool _loaded = false;
  int _action = 0;

  @override
  void visibilityChanged() {
    _action++;
    if (!active || _loaded) return;
    final generation = visibilityGeneration;
    _initialLoad = session.refresh(() => active && generation == visibilityGeneration).then((result) {
      if (!active || generation != visibilityGeneration || result == null) return;
      _loaded = true;
      if (result.getFailure()?.type == LoadConnectedAgentsFailureType.unauthenticated) recoverSession();
    });
  }

  void select(CoachAssistant assistant) {
    if (!active || assistant == state.assistant) return;
    _action++;
    emit((state as CoachSelectionPresentationViewState).copyWith(assistant: assistant));
  }

  Future<void> connect() async {
    if (!active) return;
    final action = ++_action;
    final assistant = state.assistant;
    if (session.hasProvider(assistant.provider)) {
      continueOnboarding();
      return;
    }
    await _initialLoad;
    if (!active || action != _action || assistant != state.assistant) return;
    if (session.hasProvider(assistant.provider)) {
      continueOnboarding();
    } else {
      setVisible(false);
      _navigator.instructions(assistant);
    }
  }
}
