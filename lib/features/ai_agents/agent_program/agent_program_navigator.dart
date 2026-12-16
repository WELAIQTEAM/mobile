import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';

class AgentProgramNavigator {
  const AgentProgramNavigator(this._app);
  final AppNavigator _app;
  void back() => _app.pop();
  void workout() => _app.go(HomeRoute.path, extra: const HomeInitialParams());
  Future<void> ask(CoachAssistant agent, String prompt) => _app.push(
    AgentSetupRoute.path,
    extra: AgentSetupInitialParams(assistant: agent, changePrompt: prompt),
  );
  void error(DisplayableError error) => _app.showError(error);
}
