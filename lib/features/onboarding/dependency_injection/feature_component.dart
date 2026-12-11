import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/data/connected_agents_repository.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_connected_agents_use_case.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_navigator.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_view_model.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_navigator.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_presentation_view_state.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_view_model.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/onboarding/first_open/first_open_view_model.dart';

void configureDependencies() {
  getIt
    ..registerFactory<ConnectedAgentsRepository>(() => ConnectedAgentsRepository(getIt()))
    ..registerFactory<LoadConnectedAgentsUseCase>(
      () => LoadConnectedAgentsUseCase(getIt<ConnectedAgentsRepository>().load),
    )
    ..registerLazySingleton<AgentSession>(() => AgentSession(getIt()))
    ..registerFactory<CoachSelectionNavigator>(() => CoachSelectionNavigator(getIt()))
    ..registerFactory<AgentSetupNavigator>(() => AgentSetupNavigator(getIt()))
    ..registerFactory<FirstOpenNavigator>(() => FirstOpenNavigator(getIt()))
    ..registerFactoryParam<CoachSelectionViewState, CoachSelectionInitialParams, dynamic>(
      (params, _) => CoachSelectionPresentationViewState.initial(params),
    )
    ..registerFactoryParam<AgentSetupViewState, AgentSetupInitialParams, dynamic>(
      (params, _) => AgentSetupPresentationViewState.initial(params, getIt<ApiEndpoints>().mcpConnectionLink),
    )
    ..registerFactoryParam<FirstOpenViewState, FirstOpenInitialParams, dynamic>(
      (params, _) => FirstOpenPresentationViewState.initial(params),
    )
    ..registerFactoryParam<CoachSelectionViewModel, CoachSelectionInitialParams, dynamic>(
      (params, _) => CoachSelectionViewModel(getIt(param1: params), getIt(), getIt()),
    )
    ..registerFactoryParam<AgentSetupViewModel, AgentSetupInitialParams, dynamic>(
      (params, _) => AgentSetupViewModel(
        getIt(param1: params),
        getIt(),
        getIt(),
        () => getIt<HomeReadSession>().reads.hasActiveProgramWithWorkouts(),
      ),
    )
    ..registerFactoryParam<FirstOpenViewModel, FirstOpenInitialParams, dynamic>(
      (params, _) => FirstOpenViewModel(getIt(param1: params), getIt(), getIt()),
    );
}
