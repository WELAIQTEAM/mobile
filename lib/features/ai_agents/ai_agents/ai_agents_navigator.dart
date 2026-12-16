import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_initial_params.dart';

class AiAgentsNavigator {
  const AiAgentsNavigator(this._app);
  final AppNavigator _app;
  Future<CoachAssistant?> connect(CoachAssistant agent) => _app.push<CoachAssistant>(
    AgentSetupRoute.path,
    extra: AgentSetupInitialParams(assistant: agent, connectOnly: true),
  );
  void open(CoachAssistant agent) =>
      _app.push(AgentProgramsRoute.path, extra: AgentProgramsInitialParams(assistant: agent));
  void error(DisplayableError error) => _app.showError(error);
}
