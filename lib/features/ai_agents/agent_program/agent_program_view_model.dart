import 'package:fitai/features/home/domain/model/failures/get_program_failure.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/ai_agents/presentation/program_errors.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_navigator.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_presentation_view_state.dart';

class AgentProgramViewModel extends AppCubit<AgentProgramViewState> {
  AgentProgramViewModel(super.initialState, this._navigator, this._programs, this._reads);
  final AgentProgramNavigator _navigator;
  final ProgramRepository _programs;
  final HomeReads _reads;
  int _request = 0;
  void back() => _navigator.back();
  void hide() => _request++;
  Future<void> refresh() async {
    final request = ++_request;
    final p = state.program;
    if (p == null) return;
    final result = await _programs.get(p.id);
    if (request != _request) return;
    result.doOn(
      success: (item) {
        if (item.id != p.id || item.createdBy != p.createdBy || !item.isOpen) {
          safeCall(_navigator)?.back();
          return;
        }
        safeEmit((state as AgentProgramPresentationViewState).copyWith(item));
      },
      fail: (failure) {
        if (failure.type == GetProgramFailureType.missing) safeCall(_navigator)?.back();
        safeCall(_navigator)?.error(failure.display);
      },
    );
  }

  void ask() {
    final p = state.program!;
    final agent = CoachAssistant.values.firstWhere((a) => a.provider == p.createdBy);
    _navigator.ask(
      agent,
      'Load my WELAIQ program “${p.title}” (ID: ${p.id}) through welaiq-mcp. Ask me what I want to change and clarify the details before making any changes.',
    );
  }

  Future<void> workout() async {
    final p = state.program!;
    await _reads.openProgram(p);
    if (!_reads.closed) safeCall(_navigator)?.workout();
  }
}
