import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_navigator.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_view_model.dart';
import 'package:fitai/features/progress/data/dio_progress_repository.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_statistics_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_week_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_history_context_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_week_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_statistics_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_navigator.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_view_model.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_navigator.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_presentation_view_state.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_view_model.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';

void configureDependencies() {
  getIt
    ..registerLazySingleton<ProgressRepository>(() => DioProgressRepository(getIt()))
    ..registerFactory<ProgressReadStore>(() => getIt<ProgressReadSession>().reads)
    ..registerFactory<LoadProgressSummaryUseCase>(() => LoadProgressSummaryUseCase(getIt(), getIt()))
    ..registerFactory<LoadProgressWeekUseCase>(
      () => LoadProgressWeekUseCase(
        getIt(),
        getIt<HomeReadSession>().reads.loadMonth,
        getIt(),
      ),
    )
    ..registerFactory<ListProgressExercisesUseCase>(() => ListProgressExercisesUseCase(getIt()))
    ..registerFactory<LoadExerciseProgressUseCase>(() => LoadExerciseProgressUseCase(getIt()))
    ..registerFactory<ListExerciseProgressSetsUseCase>(() => ListExerciseProgressSetsUseCase(getIt()))
    ..registerFactory<LoadExerciseHistoryContextUseCase>(() => LoadExerciseHistoryContextUseCase(getIt(), getIt()))
    ..registerFactory<LoadStatisticsUseCase>(() => LoadStatisticsUseCase(getIt(), getIt()))
    ..registerFactory<CalculateProgressStatisticsUseCase>(CalculateProgressStatisticsUseCase.new)
    ..registerFactory<CalculateProgressWeekUseCase>(CalculateProgressWeekUseCase.new)
    ..registerLazySingleton<ProgressReadSession>(
      () => ProgressReadSession(() => ProgressReads(getIt(), getIt())),
    )
    ..registerFactory<AllExercisesNavigator>(() => AllExercisesNavigator(getIt()))
    ..registerFactoryParam<AllExercisesViewState, AllExercisesInitialParams, dynamic>(
      (p, _) => AllExercisesPresentationViewState.initial(p),
    )
    ..registerFactoryParam<AllExercisesViewModel, AllExercisesInitialParams, dynamic>(
      (p, _) => AllExercisesViewModel(getIt(param1: p), p, getIt(), getIt(), getIt()),
    )
    ..registerFactory<MetricDetailNavigator>(() => MetricDetailNavigator(getIt()))
    ..registerFactoryParam<MetricDetailViewState, MetricDetailInitialParams, dynamic>(
      (p, _) => MetricDetailPresentationViewState.initial(p),
    )
    ..registerFactoryParam<MetricDetailViewModel, MetricDetailInitialParams, dynamic>(
      (p, _) => MetricDetailViewModel(
        getIt(param1: p),
        getIt(),
        getIt(),
        getIt(),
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
        getIt(),
        getIt(),
        getIt(),
        getIt<HomeReadSession>().reads,
      ),
    )
    ..registerFactoryParam<ExerciseProgressViewModel, ExerciseProgressInitialParams, dynamic>(
      (params, _) => ExerciseProgressViewModel(getIt(param1: params), params, getIt(), getIt(), getIt(), getIt()),
    );
}
