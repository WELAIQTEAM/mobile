import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/ai_agents/presentation/program_errors.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_navigator.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_presentation_view_state.dart';

class AgentProgramsViewModel extends AppCubit<AgentProgramsViewState> {
  AgentProgramsViewModel(super.initialState, this._navigator, this.assistant, this._programs);
  final AgentProgramsNavigator _navigator;
  final CoachAssistant assistant;
  final ProgramRepository _programs;
  int _request = 0;
  void back() => _navigator.back();
  void create() => _navigator.create(assistant);
  void open(TrainingProgram program) => _navigator.open(program);
  void hide() => _request++;
  Future<void> refresh() async {
    final request = ++_request;
    final result = await _programs.byAuthor(assistant.provider);
    if (request != _request) return;
    result.doOn(
      success: (items) => safeEmit((state as AgentProgramsPresentationViewState).copyWith(items)),
      fail: (failure) => safeCall(_navigator)?.error(failure.display),
    );
  }
}
