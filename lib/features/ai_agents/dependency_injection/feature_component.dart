import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_initial_params.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_navigator.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_view_model.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_navigator.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_view_model.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_navigator.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_view_model.dart';

void configureDependencies() {
  getIt
    ..registerFactory<AiAgentsNavigator>(() => AiAgentsNavigator(getIt()))
    ..registerFactory<AgentProgramsNavigator>(() => AgentProgramsNavigator(getIt()))
    ..registerFactory<AgentProgramNavigator>(() => AgentProgramNavigator(getIt()))
    ..registerFactoryParam<AiAgentsViewState, AiAgentsInitialParams, dynamic>(
      (params, _) => AiAgentsPresentationViewState.initial(params),
    )
    ..registerFactoryParam<AgentProgramsViewState, AgentProgramsInitialParams, dynamic>(
      (params, _) => AgentProgramsPresentationViewState.initial(params),
    )
    ..registerFactoryParam<AgentProgramViewState, AgentProgramInitialParams, dynamic>(
      (params, _) => AgentProgramPresentationViewState.initial(params),
    )
    ..registerFactoryParam<AiAgentsViewModel, AiAgentsInitialParams, dynamic>(
      (params, _) => AiAgentsViewModel(getIt(param1: params), getIt(), getIt(), getIt()),
    )
    ..registerFactoryParam<AgentProgramsViewModel, AgentProgramsInitialParams, dynamic>(
      (params, _) => AgentProgramsViewModel(getIt(param1: params), getIt(), params.assistant, getIt()),
    )
    ..registerFactoryParam<AgentProgramViewModel, AgentProgramInitialParams, dynamic>(
      (params, _) => AgentProgramViewModel(getIt(param1: params), getIt(), getIt(), getIt<HomeReadSession>().reads),
    );
}
