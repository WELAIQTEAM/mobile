import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_view_model.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_navigator.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_view_model.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_navigator.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_presentation_view_state.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/progress/data/dio_progress_repository.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_navigator.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_view_model.dart';

import 'package:fitai/features/progress/data/progress_reads.dart';

void configureDependencies() {
  getIt
    ..registerLazySingleton<ProgressRepository>(() => DioProgressRepository(getIt()))
    ..registerFactory<LoadProgressSummaryUseCase>(() => LoadProgressSummaryUseCase(getIt()))
    ..registerFactory<ListProgressExercisesUseCase>(() => ListProgressExercisesUseCase(getIt()))
    ..registerFactory<LoadExerciseProgressUseCase>(() => LoadExerciseProgressUseCase(getIt()))
    ..registerFactory<ListExerciseProgressSetsUseCase>(() => ListExerciseProgressSetsUseCase(getIt()))
    ..registerLazySingleton<ProgressReadSession>(
      () => ProgressReadSession(() => ProgressReads(getIt(), getIt(), getIt(), getIt())),
    )
    ..registerFactory<AllExercisesNavigator>(() => AllExercisesNavigator(getIt()))
    ..registerFactoryParam<AllExercisesViewState, AllExercisesInitialParams, dynamic>(
      (p, _) => AllExercisesPresentationViewState.initial(p),
    )
    ..registerFactoryParam<AllExercisesViewModel, AllExercisesInitialParams, dynamic>(
      (p, _) => AllExercisesViewModel(getIt(param1: p), p, getIt(), getIt<ProgressReadSession>().reads),
    )
    ..registerFactory<MetricDetailNavigator>(() => MetricDetailNavigator(getIt()))
    ..registerFactoryParam<MetricDetailViewState, MetricDetailInitialParams, dynamic>(
      (p, _) => MetricDetailPresentationViewState.initial(p),
    )
    ..registerFactoryParam<MetricDetailViewModel, MetricDetailInitialParams, dynamic>(
      (p, _) => MetricDetailViewModel(
        getIt(param1: p),
        getIt(),
        getIt<ProgressReadSession>().reads,
        getIt<HomeReadSession>().reads,
      ),
    )
    ..registerFactory<ProgressNavigator>(() => ProgressNavigator(getIt()))
    ..registerFactory<ExerciseProgressNavigator>(() => ExerciseProgressNavigator(getIt()))
    ..registerFactoryParam<ProgressViewState, ProgressInitialParams, dynamic>(
      (params, _) => ProgressPresentationViewState.initial(params),
    )
    ..registerFactoryParam<ExerciseProgressViewState, ExerciseProgressInitialParams, dynamic>(
      (params, _) => ExerciseProgressPresentationViewState.initial(params),
    )
    ..registerFactoryParam<ProgressViewModel, ProgressInitialParams, dynamic>(
      (params, _) => ProgressViewModel(
        getIt(param1: params),
        getIt(),
        getIt<ProgressReadSession>().reads,
        getIt<HomeReadSession>().reads,
      ),
    )
    ..registerFactoryParam<ExerciseProgressViewModel, ExerciseProgressInitialParams, dynamic>(
      (params, _) =>
          ExerciseProgressViewModel(getIt(param1: params), params, getIt(), getIt(), getIt(), getIt(), getIt()),
    );
}
