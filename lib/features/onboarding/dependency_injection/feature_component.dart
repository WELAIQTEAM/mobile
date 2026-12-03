import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/data/connected_agents_repository.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_connected_agents_use_case.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_initial_params.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_navigator.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_view_model.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_navigator.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_presentation_view_state.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_view_model.dart';
import 'package:fitai/features/onboarding/domain/use_cases/read_onboarding_answers_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/save_onboarding_answers_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/onboarding/data/shared_preferences_onboarding_repository.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fitai/features/onboarding/domain/use_cases/finish_onboarding_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_onboarding_answers_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/select_onboarding_gender_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/update_onboarding_weight_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/update_onboarding_strength_use_case.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_navigator.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_presentation_view_state.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_view_model.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/onboarding/first_open/first_open_view_model.dart';

void configureDependencies() {
  if (!getIt.isRegistered<ReadOnboardingAnswersUseCase>()) {
    getIt.registerFactory<ReadOnboardingAnswersUseCase>(
      () => ReadOnboardingAnswersUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<SaveOnboardingAnswersUseCase>()) {
    getIt.registerFactory<SaveOnboardingAnswersUseCase>(
      () => SaveOnboardingAnswersUseCase(getIt()),
    );
  }
  if (getIt.isRegistered<OnboardingRepository>()) return;
  getIt
    ..registerFactory<ConnectedAgentsRepository>(() => ConnectedAgentsRepository(getIt()))
    ..registerFactory<LoadConnectedAgentsUseCase>(
      () => LoadConnectedAgentsUseCase(getIt<ConnectedAgentsRepository>().load),
    )
    ..registerLazySingleton<AgentSession>(() => AgentSession(getIt()))
    ..registerLazySingleton<OnboardingRepository>(
      () => SharedPreferencesOnboardingRepository(getIt()),
    )
    ..registerFactory<SelectOnboardingGenderUseCase>(
      SelectOnboardingGenderUseCase.new,
    )
    ..registerFactory<UpdateOnboardingWeightUseCase>(
      UpdateOnboardingWeightUseCase.new,
    )
    ..registerFactory<UpdateOnboardingStrengthUseCase>(
      UpdateOnboardingStrengthUseCase.new,
    )
    ..registerFactory<LoadOnboardingAnswersUseCase>(
      () => LoadOnboardingAnswersUseCase(getIt()),
    )
    ..registerFactory<FinishOnboardingUseCase>(
      () => FinishOnboardingUseCase(getIt(), getIt()),
    )
    ..registerFactory<CoachSelectionNavigator>(() => CoachSelectionNavigator(getIt()))
    ..registerFactory<ChatGptSetupNavigator>(() => ChatGptSetupNavigator(getIt()))
    ..registerFactory<FirstOpenNavigator>(() => FirstOpenNavigator(getIt()))
    ..registerFactory<OnboardingNavigator>(() => OnboardingNavigator(getIt()))
    ..registerFactoryParam<CoachSelectionViewState, CoachSelectionInitialParams, dynamic>(
      (params, _) => CoachSelectionPresentationViewState.initial(params),
    )
    ..registerFactoryParam<ChatGptSetupViewState, ChatGptSetupInitialParams, dynamic>(
      (params, _) => ChatGptSetupPresentationViewState.initial(params, getIt<ApiEndpoints>().mcpConnectionLink),
    )
    ..registerFactoryParam<FirstOpenViewState, FirstOpenInitialParams, dynamic>(
      (params, _) => FirstOpenPresentationViewState.initial(params),
    )
    ..registerFactoryParam<OnboardingViewState, OnboardingInitialParams, dynamic>(
      (params, _) => OnboardingPresentationViewState.initial(params),
    )
    ..registerFactoryParam<CoachSelectionViewModel, CoachSelectionInitialParams, dynamic>(
      (params, _) => CoachSelectionViewModel(getIt(param1: params), getIt(), getIt()),
    )
    ..registerFactoryParam<ChatGptSetupViewModel, ChatGptSetupInitialParams, dynamic>(
      (params, _) => ChatGptSetupViewModel(getIt(param1: params), getIt(), getIt()),
    )
    ..registerFactoryParam<FirstOpenViewModel, FirstOpenInitialParams, dynamic>(
      (params, _) => FirstOpenViewModel(getIt(param1: params), getIt(), getIt()),
    )
    ..registerFactoryParam<OnboardingViewModel, OnboardingInitialParams, dynamic>(
      (params, _) => OnboardingViewModel(
        getIt(param1: params),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        params,
      ),
    );
}
