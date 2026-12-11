import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

class AgentSetupInitialParams {
  const AgentSetupInitialParams({required this.assistant});
  final CoachAssistant assistant;

  static AgentSetupInitialParams fromRouteExtra(Object? extra) =>
      extra is AgentSetupInitialParams ? extra : const AgentSetupInitialParams(assistant: CoachAssistant.other);
}
