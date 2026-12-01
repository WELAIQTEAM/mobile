import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/splash/domain/use_cases/resolve_launch_destination_use_case.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';
import 'package:fitai/features/splash/splash_navigator.dart';
import 'package:fitai/features/splash/splash_presentation_view_state.dart';
import 'package:fitai/features/splash/splash_view_model.dart';

/// Registers dependencies owned by the Splash feature.
void configureDependencies() {
  getIt
    ..registerFactory<ResolveLaunchDestinationUseCase>(
      () => ResolveLaunchDestinationUseCase(getIt(), getIt()),
    )
    ..registerFactory<SplashNavigator>(() => SplashNavigator(getIt()))
    ..registerFactoryParam<SplashViewState, SplashInitialParams, dynamic>(
      (params, _) => SplashPresentationViewState.initial(params),
    )
    ..registerFactoryParam<SplashViewModel, SplashInitialParams, dynamic>(
      (params, _) => SplashViewModel(
        getIt(param1: params),
        getIt(),
        getIt(),
        () => getIt<HomeReadSession>().reads.load(DateTime.now()),
      ),
    );
}
