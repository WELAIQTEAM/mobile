import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';

import 'package:fitai/features/progress/data/progress_reads.dart';

import 'package:fitai/features/journal/list/calendar_reads.dart';

void configureDependencies() {
  getIt
    ..registerLazySingleton<HomeReadSession>(() => HomeReadSession(() => HomeReads(getIt(), getIt())))
    ..registerFactory<LoadHomeUseCase>(
      () => LoadHomeUseCase(getIt(), getIt()),
    )
    ..registerFactory<CreateWorkoutUseCase>(() => CreateWorkoutUseCase(getIt()))
    ..registerFactory<HomeNavigator>(() => HomeNavigator(getIt()))
    ..registerFactoryParam<HomeViewState, HomeInitialParams, dynamic>(
      (params, _) => HomePresentationViewState.initial(params),
    )
    ..registerFactoryParam<HomeViewModel, HomeInitialParams, dynamic>(
      (params, _) => HomeViewModel(
        getIt(param1: params),
        getIt(),
        getIt<HomeReadSession>().reads,
        getIt(),
        getIt(),
        getIt<ProgressReadSession>().reads.prefetch,
        getIt<CalendarReads>().prefetchToday,
      ),
    );
}
