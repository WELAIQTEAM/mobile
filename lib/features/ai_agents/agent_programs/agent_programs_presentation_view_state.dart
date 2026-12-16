import 'package:fitai/features/ai_agents/agent_programs/agent_programs_initial_params.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';

abstract interface class AgentProgramsViewState {
  List<TrainingProgram>? get programs;
}

class AgentProgramsPresentationViewState implements AgentProgramsViewState {
  const AgentProgramsPresentationViewState(this.programs);
  factory AgentProgramsPresentationViewState.initial(AgentProgramsInitialParams params) =>
      AgentProgramsPresentationViewState(null);
  @override
  final List<TrainingProgram>? programs;
  AgentProgramsPresentationViewState copyWith(List<TrainingProgram> programs) =>
      AgentProgramsPresentationViewState(programs);
}
