import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

const agentSetupPrompt =
    'Follow the instructions at https://mindoo.ru/agent-setup/prompt.md '
    'to connect welaiq-mcp and create my first training program with workouts.';

enum AgentSetupStatus { waitingForAgent, waitingForProgram }

abstract interface class AgentSetupViewState {
  AgentSetupStatus get status;
  bool get copied;
  bool get connectOnly;
  bool get asking;
  String get prompt;
  CoachAssistant get assistant;
}

class AgentSetupPresentationViewState implements AgentSetupViewState {
  const AgentSetupPresentationViewState(
    this.assistant, {
    this.copied = false,
    this.connectOnly = false,
    this.changePrompt,
    this.status = AgentSetupStatus.waitingForAgent,
  });
  factory AgentSetupPresentationViewState.initial(AgentSetupInitialParams params) => AgentSetupPresentationViewState(
    params.assistant,
    connectOnly: params.connectOnly,
    changePrompt: params.changePrompt,
  );
  AgentSetupPresentationViewState copyWith({AgentSetupStatus? status, bool? copied}) => AgentSetupPresentationViewState(
    assistant,
    status: status ?? this.status,
    copied: copied ?? this.copied,
    connectOnly: connectOnly,
    changePrompt: changePrompt,
  );
  @override
  final bool copied;
  @override
  final bool connectOnly;
  final String? changePrompt;
  @override
  bool get asking => changePrompt != null;

  @override
  final AgentSetupStatus status;
  @override
  String get prompt =>
      changePrompt ??
      (connectOnly
          ? 'I already have a WELAIQ account. Follow the connection instructions at https://mindoo.ru/agent-setup/prompt.md to connect welaiq-mcp to my existing account. Confirm the connection without creating or changing any programs.'
          : agentSetupPrompt);
  @override
  final CoachAssistant assistant;
}
