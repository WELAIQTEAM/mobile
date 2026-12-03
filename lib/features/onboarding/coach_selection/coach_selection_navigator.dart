import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_navigator.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';

class CoachSelectionNavigator extends CoachConnectionNavigator {
  const CoachSelectionNavigator(super.app);
  @override
  void back() => app.canPop ? app.pop() : signIn();
  void instructions(CoachAssistant assistant) =>
      app.push(ChatGptSetupRoute.path, extra: ChatGptSetupInitialParams(assistant: assistant));
}
