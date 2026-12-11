import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_view_model.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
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

  Future<void> connect(CoachAssistant assistant) async {
    if (!active) return;
    final action = ++_action;
    if (!session.hasProvider(assistant.provider)) await _initialLoad;
    if (!active || action != _action) return;
    setVisible(false);
    _navigator.instructions(assistant);
  }
}
