import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/auth/domain/use_cases/get_current_subject_use_case.dart';
import 'package:fitai/features/auth/domain/use_cases/authenticate_use_case.dart';
import 'package:fitai/features/auth/domain/use_cases/get_access_token_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/auth/data/auth_interceptor.dart';
import 'package:fitai/features/auth/data/logto_auth_service.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/auth/domain/use_cases/resolve_auth_destination_use_case.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_out_use_case.dart';

/// Registers authentication infrastructure shared by API repositories.
void configureDependencies({void Function(String?)? selectSession}) {
  if (!getIt.isRegistered<GetCurrentSubjectUseCase>()) {
    getIt.registerFactory<GetCurrentSubjectUseCase>(
      () => GetCurrentSubjectUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<AuthenticateUseCase>()) {
    getIt.registerFactory<AuthenticateUseCase>(
      () => AuthenticateUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetAccessTokenUseCase>()) {
    getIt.registerFactory<GetAccessTokenUseCase>(
      () => GetAccessTokenUseCase(getIt()),
    );
  }
  getIt.registerFactory<SignOutUseCase>(() => SignOutUseCase(getIt(), () => selectSession?.call(null)));
  if (getIt.isRegistered<AuthRepository>()) return;
  getIt
    ..registerLazySingleton<AuthRepository>(() => LogtoAuthService(getIt(), getIt()))
    ..registerLazySingleton<AuthInterceptor>(
      () => AuthInterceptor(authRepository: getIt()),
    )
    ..registerFactory<ResolveAuthDestinationUseCase>(
      () => ResolveAuthDestinationUseCase(
        getIt(),
        () => getIt<HomeReadSession>().reads.hasActiveProgramWithWorkouts(),
        selectSession,
      ),
    )
    ..registerFactory<SignInUseCase>(() => SignInUseCase(getIt(), getIt()));
}
