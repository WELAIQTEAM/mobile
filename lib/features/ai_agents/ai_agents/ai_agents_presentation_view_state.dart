import 'package:fitai/features/ai_agents/ai_agents/ai_agents_initial_params.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

typedef AgentCount = ({int? total, int active});

abstract interface class AiAgentsViewState {
  Map<CoachAssistant, AgentCount>? get agents;
}

class AiAgentsPresentationViewState implements AiAgentsViewState {
  const AiAgentsPresentationViewState(this.agents);
  factory AiAgentsPresentationViewState.initial(AiAgentsInitialParams params) => AiAgentsPresentationViewState(null);
  @override
  final Map<CoachAssistant, AgentCount>? agents;
  AiAgentsPresentationViewState copyWith(Map<CoachAssistant, AgentCount> agents) =>
      AiAgentsPresentationViewState(agents);
}
