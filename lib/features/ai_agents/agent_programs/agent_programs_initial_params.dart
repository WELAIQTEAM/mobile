import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

class AgentProgramsInitialParams {
  const AgentProgramsInitialParams({required this.assistant});
  final CoachAssistant assistant;
  static AgentProgramsInitialParams fromRouteExtra(Object? extra) =>
      extra is AgentProgramsInitialParams ? extra : const AgentProgramsInitialParams(assistant: CoachAssistant.other);
}
