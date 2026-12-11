import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_navigator.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

class CoachSelectionNavigator extends CoachConnectionNavigator {
  const CoachSelectionNavigator(super.app);
  @override
  void back() => app.canPop ? app.pop() : signIn();
  void instructions(CoachAssistant assistant) =>
      app.push(AgentSetupRoute.path, extra: AgentSetupInitialParams(assistant: assistant));
}
