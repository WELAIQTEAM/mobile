import 'package:fitai/features/onboarding/first_open/domain/use_cases/get_first_open_last_step_reached_use_case.dart';
import 'package:fitai/features/onboarding/first_open/domain/use_cases/mark_first_open_last_step_reached_use_case.dart';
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
import 'package:fitai/features/onboarding/first_open/data/shared_preferences_first_open_repository.dart';
import 'package:fitai/features/onboarding/first_open/domain/repositories/first_open_repository.dart';
import 'package:fitai/features/onboarding/first_open/domain/use_cases/complete_first_open_use_case.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/onboarding/first_open/first_open_view_model.dart';

void configureDependencies() {
  if (!getIt.isRegistered<GetFirstOpenLastStepReachedUseCase>()) {
    getIt.registerFactory<GetFirstOpenLastStepReachedUseCase>(
      () => GetFirstOpenLastStepReachedUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<MarkFirstOpenLastStepReachedUseCase>()) {
    getIt.registerFactory<MarkFirstOpenLastStepReachedUseCase>(
      () => MarkFirstOpenLastStepReachedUseCase(getIt()),
    );
  }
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
    ..registerLazySingleton<OnboardingRepository>(
      () => SharedPreferencesOnboardingRepository(getIt()),
    )
    ..registerLazySingleton<FirstOpenRepository>(
      () => SharedPreferencesFirstOpenRepository(getIt()),
    )
    ..registerFactory<CompleteFirstOpenUseCase>(
      () => CompleteFirstOpenUseCase(getIt()),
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
    ..registerFactory<FirstOpenNavigator>(() => FirstOpenNavigator(getIt()))
    ..registerFactory<OnboardingNavigator>(() => OnboardingNavigator(getIt()))
    ..registerFactoryParam<FirstOpenViewState, FirstOpenInitialParams, dynamic>(
      (params, _) => FirstOpenPresentationViewState.initial(params),
    )
    ..registerFactoryParam<
      OnboardingViewState,
      OnboardingInitialParams,
      dynamic
    >((params, _) => OnboardingPresentationViewState.initial(params))
    ..registerFactoryParam<FirstOpenViewModel, FirstOpenInitialParams, dynamic>(
      (params, _) =>
          FirstOpenViewModel(getIt(param1: params), getIt(), getIt()),
    )
    ..registerFactoryParam<
      OnboardingViewModel,
      OnboardingInitialParams,
      dynamic
    >(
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
