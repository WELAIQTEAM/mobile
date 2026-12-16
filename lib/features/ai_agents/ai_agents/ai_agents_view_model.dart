import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/ai_agents/presentation/program_errors.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_navigator.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_presentation_view_state.dart';

class AiAgentsViewModel extends AppCubit<AiAgentsViewState> {
  AiAgentsViewModel(super.initialState, this._navigator, this._session, this._programs);
  final AiAgentsNavigator _navigator;
  final AgentSession _session;
  final ProgramRepository _programs;
  int _request = 0;
  bool _navigating = false;
  void hide() => _request++;
  Future<void> refresh() async {
    if (_navigating) return;
    final request = ++_request;
    final account = _session.generation;
    bool current() => safeCall(_session)?.generation == account && request == _request;
    final result = await _session.refresh(current);
    if (!current() || result == null) return;
    result.doOn(fail: (failure) => _navigator.error(failure.display));
    if (result.isFailure) return;
    final connected = CoachAssistant.values.where((a) => _session.hasProvider(a.provider));
    final counts = <CoachAssistant, AgentCount>{};
    bool reported = false;
    await Future.wait(
      connected.map((agent) async {
        final response = await _programs.byAuthor(agent.provider);
        if (!current()) return;
        response.doOn(
          success: (items) =>
              counts[agent] = (total: items.length, active: items.where((p) => p.status == 'active').length),
          fail: (failure) {
            counts[agent] = state.agents?[agent] ?? (total: null, active: 0);
            if (!reported && !failure.display.cancelled) {
              reported = true;
              _navigator.error(failure.display);
            }
          },
        );
      }),
    );
    if (current()) safeEmit((state as AiAgentsPresentationViewState).copyWith(Map.unmodifiable(counts)));
  }

  Future<void> select(CoachAssistant agent) async {
    if (_navigating || state.agents == null) return;
    _navigating = true;
    hide();
    try {
      if (state.agents!.containsKey(agent) || await _navigator.connect(agent) == agent) {
        safeCall(_navigator)?.open(agent);
        return;
      }
    } finally {
      _navigating = false;
    }
    await safeCall(this)?.refresh();
  }
}
