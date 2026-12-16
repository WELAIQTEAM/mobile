import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

class AgentSetupInitialParams {
  const AgentSetupInitialParams({required this.assistant, this.connectOnly = false, this.changePrompt});
  final CoachAssistant assistant;
  final bool connectOnly;
  final String? changePrompt;

  static AgentSetupInitialParams fromRouteExtra(Object? extra) =>
      extra is AgentSetupInitialParams ? extra : const AgentSetupInitialParams(assistant: CoachAssistant.other);
}
