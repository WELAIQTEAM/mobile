import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/workouts/data/dio_exercise_repository.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/data/url_launcher_exercise_video_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_video_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/open_exercise_video_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';

void configureDependencies() {
  if (getIt.isRegistered<WorkoutRepository>()) return;
  getIt
    ..registerLazySingleton<WorkoutRepository>(
      () => DioWorkoutRepository(getIt()),
    )
    ..registerLazySingleton<ExerciseRepository>(
      () => DioExerciseRepository(getIt()),
    )
    ..registerLazySingleton<ExerciseVideoRepository>(
      UrlLauncherExerciseVideoRepository.new,
    )
    ..registerFactory<LoadWorkoutOverviewUseCase>(
      () => LoadWorkoutOverviewUseCase(getIt(), getIt()),
    )
    ..registerFactory<StartWorkoutUseCase>(
      () => StartWorkoutUseCase(getIt()),
    )
    ..registerFactory<OpenExerciseVideoUseCase>(
      () => OpenExerciseVideoUseCase(getIt()),
    )
    ..registerFactory<WorkoutOverviewNavigator>(
      () => WorkoutOverviewNavigator(getIt()),
    )
    ..registerFactory<WorkoutNavigator>(() => WorkoutNavigator(getIt()))
    ..registerFactoryParam<
      WorkoutOverviewViewState,
      WorkoutOverviewInitialParams,
      dynamic
    >(
      (params, _) => WorkoutOverviewPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutViewState, WorkoutInitialParams, dynamic>(
      (params, _) => WorkoutPresentationViewState.initial(params),
    )
    ..registerFactoryParam<
      WorkoutOverviewViewModel,
      WorkoutOverviewInitialParams,
      dynamic
    >(
      (params, _) => WorkoutOverviewViewModel(
        getIt(param1: params),
        params,
        getIt(),
        getIt(),
        getIt(),
        getIt(),
      ),
    )
    ..registerFactoryParam<WorkoutViewModel, WorkoutInitialParams, dynamic>(
      (params, _) => WorkoutViewModel(getIt(param1: params), getIt(), getIt()),
    );
}
