import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

const agentSetupPrompt =
    'Follow the instructions at https://mindoo.ru/agent-setup/prompt.md '
    'to connect welaiq-mcp and create my first training program with workouts.';

enum AgentSetupStatus { waitingForAgent, waitingForProgram }

abstract interface class AgentSetupViewState {
  AgentSetupStatus get status;
  String get prompt;
  CoachAssistant get assistant;
}

class AgentSetupPresentationViewState implements AgentSetupViewState {
  const AgentSetupPresentationViewState(this.assistant, {this.status = AgentSetupStatus.waitingForAgent});
  factory AgentSetupPresentationViewState.initial(AgentSetupInitialParams params) =>
      AgentSetupPresentationViewState(params.assistant);
  AgentSetupPresentationViewState copyWith({required AgentSetupStatus status}) =>
      AgentSetupPresentationViewState(assistant, status: status);

  @override
  final AgentSetupStatus status;
  @override
  String get prompt => agentSetupPrompt;
  @override
  final CoachAssistant assistant;
}
