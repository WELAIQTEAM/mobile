import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/profile/data/dio_profile_repository.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

void configureDependencies() {
  getIt.registerLazySingleton<ProfileRepository>(
    () => DioProfileRepository(getIt()),
  );
}
