import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/new_program/new_program_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_initial_params.dart';

class AgentProgramsNavigator {
  const AgentProgramsNavigator(this._app);
  final AppNavigator _app;
  void back() => _app.pop();
  Future<void> create(CoachAssistant agent) =>
      _app.push(NewProgramRoute.path, extra: NewProgramInitialParams(assistant: agent));
  Future<void> open(TrainingProgram program) =>
      _app.push(AgentProgramRoute.path, extra: AgentProgramInitialParams(program: program));
  void error(DisplayableError error) => _app.showError(error);
}
