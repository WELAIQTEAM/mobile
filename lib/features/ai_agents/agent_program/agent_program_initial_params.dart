import 'package:fitai/features/home/domain/model/training_program.dart';

class AgentProgramInitialParams {
  const AgentProgramInitialParams({required this.program});
  final TrainingProgram? program;
  static AgentProgramInitialParams fromRouteExtra(Object? extra) =>
      extra is AgentProgramInitialParams ? extra : const AgentProgramInitialParams(program: null);
}
