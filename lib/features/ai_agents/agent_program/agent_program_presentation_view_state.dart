import 'package:fitai/features/ai_agents/agent_program/agent_program_initial_params.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';

abstract interface class AgentProgramViewState {
  TrainingProgram? get program;
}

class AgentProgramPresentationViewState implements AgentProgramViewState {
  const AgentProgramPresentationViewState(this.program);
  factory AgentProgramPresentationViewState.initial(AgentProgramInitialParams params) =>
      AgentProgramPresentationViewState(params.program);
  @override
  final TrainingProgram? program;
  AgentProgramPresentationViewState copyWith(TrainingProgram program) => AgentProgramPresentationViewState(program);
}
