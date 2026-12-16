import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_navigator.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_presentation_view_state.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_view_model.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_exercise_history_use_case.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_navigator.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/use_cases/edit_workout_order_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/swap_superset_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/preview_replacement_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/replace_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_rest_seconds_use_case.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_navigator.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_extra_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_input_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_previous_exercise_note_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/recall_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_transition_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/open_exercise_video_url_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/list_workouts_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/prepare_workout_finish_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/correct_workout_finish_time_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/skip_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/correct_skipped_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/cancel_workout_exercise_selection_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_selected_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_completion_preview_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/workouts/data/dio_exercise_repository.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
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
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_navigator.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_presentation_view_state.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_view_model.dart';

void configureDependencies({
  void Function(Workout) Function()? completionObserver,
  void Function(String) Function()? discardObserver,
}) {
  getIt.registerLazySingleton<ExerciseVideoCache>(ExerciseVideoCache.new);
  getIt.registerLazySingleton<ExerciseVideoWarmup>(() => ExerciseVideoWarmup(getIt()));
  getIt.registerFactory<AddExtraWorkoutSetUseCase>(AddExtraWorkoutSetUseCase.new);
  getIt.registerFactory<ChangeWorkoutSetInputUseCase>(ChangeWorkoutSetInputUseCase.new);
  getIt.registerFactory<WatchSync>(() => WatchSync(getIt()));
  getIt.registerFactory<RecallWorkoutSetUseCase>(RecallWorkoutSetUseCase.new);
  getIt.registerFactory<LoadWorkoutExerciseHistoryUseCase>(() => LoadWorkoutExerciseHistoryUseCase(getIt(), getIt()));
  getIt.registerFactory<LoadPreviousExerciseNoteUseCase>(() => LoadPreviousExerciseNoteUseCase(getIt()));
  getIt.registerFactory<ResolveWorkoutTransitionUseCase>(
    () => ResolveWorkoutTransitionUseCase(getIt()),
  );
  getIt.registerFactory<LogWorkoutSetUseCase>(
    () => LogWorkoutSetUseCase(getIt()),
  );
  getIt.registerFactory<ResolveWorkoutProgressUseCase>(
    ResolveWorkoutProgressUseCase.new,
  );
  getIt.registerFactory<OpenExerciseVideoUrlUseCase>(
    () => OpenExerciseVideoUrlUseCase(getIt()),
  );
  getIt.registerFactory<GetExerciseByIdUseCase>(
    () => GetExerciseByIdUseCase(getIt()),
  );
  getIt.registerFactory<ListWorkoutsUseCase>(
    () => ListWorkoutsUseCase(getIt()),
  );
  getIt.registerFactory<GetWorkoutByIdUseCase>(
    () => GetWorkoutByIdUseCase(getIt()),
  );
  getIt.registerFactory<UpdateWorkoutSetUseCase>(
    () => UpdateWorkoutSetUseCase(getIt()),
  );
  getIt.registerFactory<DeleteWorkoutSetUseCase>(
    () => DeleteWorkoutSetUseCase(getIt()),
  );
  getIt.registerFactory<PrepareWorkoutFinishUseCase>(() => PrepareWorkoutFinishUseCase(getIt()));
  getIt.registerFactory<FinishWorkoutUseCase>(
    () => FinishWorkoutUseCase(getIt(), completionObserver?.call()),
  );
  getIt.registerFactory<DeleteWorkoutUseCase>(
    () => DeleteWorkoutUseCase(getIt(), discardObserver?.call()),
  );
  getIt.registerFactory<AddPlannedExerciseUseCase>(() => AddPlannedExerciseUseCase(getIt()));
  getIt.registerFactory<RemovePlannedExerciseUseCase>(
    () => RemovePlannedExerciseUseCase(getIt()),
  );
  getIt.registerFactory<CorrectWorkoutFinishTimeUseCase>(
    () => CorrectWorkoutFinishTimeUseCase(getIt()),
  );
  getIt.registerFactory<UpdateWorkoutExecutionNotesUseCase>(
    () => UpdateWorkoutExecutionNotesUseCase(getIt()),
  );
  getIt.registerFactory<SkipWorkoutExerciseUseCase>(
    () => SkipWorkoutExerciseUseCase(getIt()),
  );
  getIt.registerFactory<CorrectSkippedWorkoutExerciseUseCase>(
    () => CorrectSkippedWorkoutExerciseUseCase(getIt()),
  );
  getIt.registerFactory<CancelWorkoutExerciseSelectionUseCase>(
    () => CancelWorkoutExerciseSelectionUseCase(getIt()),
  );
  getIt.registerFactory<ChangeSelectedWorkoutExerciseUseCase>(
    () => ChangeSelectedWorkoutExerciseUseCase(getIt()),
  );
  getIt.registerFactory<GetWorkoutCompletionPreviewUseCase>(
    () => GetWorkoutCompletionPreviewUseCase(getIt()),
  );
  getIt.registerFactory<EditWorkoutOrderUseCase>(EditWorkoutOrderUseCase.new);
  getIt.registerFactory<ReorderWorkoutExercisesUseCase>(() => ReorderWorkoutExercisesUseCase(getIt()));
  getIt.registerFactory<SwapSupersetExercisesUseCase>(() => SwapSupersetExercisesUseCase(getIt(), getIt()));
  getIt.registerFactory<PreviewReplacementUseCase>(() => PreviewReplacementUseCase(getIt()));
  getIt.registerFactory<ReplacePlannedExerciseUseCase>(() => ReplacePlannedExerciseUseCase(getIt()));
  getIt.registerFactory<UpdateRestSecondsUseCase>(() => UpdateRestSecondsUseCase(getIt()));
  getIt.registerLazySingleton<WorkoutRepository>(
    () => DioWorkoutRepository(getIt()),
  );
  getIt.registerLazySingleton<ExerciseRepository>(
    () => DioExerciseRepository(getIt()),
  );
  getIt.registerLazySingleton<ExerciseVideoRepository>(
    UrlLauncherExerciseVideoRepository.new,
  );
  getIt.registerFactory<LoadWorkoutOverviewUseCase>(
    () => LoadWorkoutOverviewUseCase(getIt(), getIt<HomeReadSession>().reads.templateFor),
  );
  getIt.registerLazySingleton<PendingWorkoutStarts>(() => PendingWorkoutStarts(getIt<ApiEndpoints>().endpoint));
  getIt.registerFactory<StartWorkoutUseCase>(
    () => StartWorkoutUseCase(getIt(), getIt(), getIt<PendingWorkoutStarts>()),
  );
  getIt.registerFactory<OpenExerciseVideoUseCase>(
    () => OpenExerciseVideoUseCase(getIt()),
  );
  getIt.registerFactory<WorkoutReorderNavigator>(() => WorkoutReorderNavigator(getIt()));
  getIt.registerFactory<WorkoutReplaceExerciseNavigator>(() => WorkoutReplaceExerciseNavigator(getIt()));
  getIt.registerFactory<ExerciseViewerNavigator>(() => ExerciseViewerNavigator(getIt()));
  getIt.registerFactory<WorkoutOverviewNavigator>(
    () => WorkoutOverviewNavigator(getIt()),
  );
  getIt.registerFactory<WorkoutCompletionNavigator>(() => WorkoutCompletionNavigator(getIt()));
  getIt.registerFactory<WorkoutNavigator>(() => WorkoutNavigator(getIt()));
  getIt.registerFactory<RestDurationNavigator>(() => RestDurationNavigator(getIt()));
  getIt.registerFactoryParam<WorkoutReorderViewState, WorkoutReorderInitialParams, dynamic>(
    (params, _) => WorkoutReorderPresentationViewState.initial(params),
  );
  getIt.registerFactoryParam<WorkoutReplaceExerciseViewState, WorkoutReplaceExerciseInitialParams, dynamic>(
    (params, _) => WorkoutReplaceExercisePresentationViewState.initial(params),
  );
  getIt.registerFactoryParam<ExerciseViewerViewState, ExerciseViewerInitialParams, dynamic>(
    (params, _) => ExerciseViewerPresentationViewState.initial(params),
  );
  getIt.registerFactoryParam<WorkoutOverviewViewState, WorkoutOverviewInitialParams, dynamic>(
    (params, _) => WorkoutOverviewPresentationViewState.initial(params),
  );
  getIt.registerFactoryParam<WorkoutCompletionViewState, WorkoutCompletionInitialParams, dynamic>(
    (params, _) => WorkoutCompletionPresentationViewState.initial(params),
  );
  getIt.registerFactoryParam<WorkoutViewState, WorkoutInitialParams, dynamic>(
    (params, _) => WorkoutPresentationViewState.initial(params, now: getIt<DioService>().serverNow),
  );
  getIt.registerFactoryParam<RestDurationViewState, RestDurationInitialParams, dynamic>(
    (params, _) => RestDurationPresentationViewState.initial(params),
  );
  getIt.registerFactoryParam<ExerciseSetsViewState, String, WorkoutViewModel>(
    (exerciseId, workout) => ExerciseSetsPresentationViewState.initial(exerciseId, workout.state),
  );
  getIt.registerFactoryParam<WorkoutReorderViewModel, WorkoutReorderInitialParams, dynamic>(
    (params, _) => WorkoutReorderViewModel(getIt(param1: params), params, getIt(), getIt(), getIt()),
  );
  getIt.registerFactoryParam<WorkoutReplaceExerciseViewModel, WorkoutReplaceExerciseInitialParams, dynamic>(
    (params, _) =>
        WorkoutReplaceExerciseViewModel(getIt(param1: params), params, getIt(), getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerFactoryParam<ExerciseViewerViewModel, ExerciseViewerInitialParams, dynamic>(
    (params, _) => ExerciseViewerViewModel(getIt(param1: params), params, getIt()),
  );
  getIt.registerFactoryParam<WorkoutOverviewViewModel, WorkoutOverviewInitialParams, dynamic>(
    (params, _) => WorkoutOverviewViewModel(
      getIt(param1: params),
      params,
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt<HomeReadSession>().reads,
    ),
  );
  getIt.registerFactoryParam<ExerciseSetsViewModel, String, WorkoutViewModel>(
    (exerciseId, workout) => ExerciseSetsViewModel(
      getIt(param1: exerciseId, param2: workout),
      workout,
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerFactoryParam<WorkoutCompletionViewModel, WorkoutCompletionInitialParams, dynamic>(
    (params, _) => WorkoutCompletionViewModel(getIt(param1: params), getIt(), getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerFactoryParam<WorkoutViewModel, WorkoutInitialParams, dynamic>(
    (params, _) => WorkoutViewModel(
      getIt(param1: params),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt<HomeReadSession>().reads.recordActiveWorkout,
    ),
  );
  getIt.registerFactoryParam<RestDurationViewModel, RestDurationInitialParams, dynamic>(
    (params, _) => RestDurationViewModel(getIt(param1: params), getIt()),
  );
}
