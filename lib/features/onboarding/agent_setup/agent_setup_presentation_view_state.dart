import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

enum AgentSetupStatus { waitingForAgent, waitingForProgram }

abstract interface class AgentSetupViewState {
  AgentSetupStatus get status;
  String get connectionLink;
  CoachAssistant get assistant;
}

class AgentSetupPresentationViewState implements AgentSetupViewState {
  const AgentSetupPresentationViewState(
    this.assistant,
    this.connectionLink, {
    this.status = AgentSetupStatus.waitingForAgent,
  });
  factory AgentSetupPresentationViewState.initial(AgentSetupInitialParams params, String link) =>
      AgentSetupPresentationViewState(params.assistant, link);
  AgentSetupPresentationViewState copyWith({required AgentSetupStatus status}) =>
      AgentSetupPresentationViewState(assistant, connectionLink, status: status);

  @override
  final AgentSetupStatus status;
  @override
  final String connectionLink;
  @override
  final CoachAssistant assistant;
}
