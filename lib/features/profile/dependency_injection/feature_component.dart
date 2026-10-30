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
  if (getIt.isRegistered<ProfileRepository>()) return;
  getIt.registerLazySingleton<ProfileRepository>(
    () => DioProfileRepository(getIt()),
  );
}
