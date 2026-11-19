import 'package:fitai/features/profile/profile/profile_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_navigator.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/features/profile/profile/profile_view_model.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/profile/domain/use_cases/save_profile_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/profile/data/dio_profile_repository.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

void configureDependencies() {
  if (!getIt.isRegistered<GetProfileUseCase>()) {
    getIt.registerFactory<GetProfileUseCase>(() => GetProfileUseCase(getIt()));
  }
  if (!getIt.isRegistered<SaveProfileUseCase>()) {
    getIt.registerFactory<SaveProfileUseCase>(
      () => SaveProfileUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<ProfileNavigator>()) {
    getIt.registerFactory<ProfileNavigator>(() => ProfileNavigator(getIt()));
  }
  if (!getIt.isRegistered<ProfileViewState>()) {
    getIt.registerFactoryParam<ProfileViewState, ProfileInitialParams, dynamic>(
      (params, _) => ProfilePresentationViewState.initial(params),
    );
  }
  if (!getIt.isRegistered<ProfileViewModel>()) {
    getIt.registerFactoryParam<ProfileViewModel, ProfileInitialParams, dynamic>(
      (params, _) => ProfileViewModel(getIt(param1: params), getIt(), getIt(), getIt()),
    );
  }
  if (getIt.isRegistered<ProfileRepository>()) return;
  getIt.registerLazySingleton<ProfileRepository>(
    () => DioProfileRepository(getIt()),
  );
}
