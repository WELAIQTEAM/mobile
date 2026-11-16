import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_navigator.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:fitai/features/workouts/domain/use_cases/activate_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/restore_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/complete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/data/local/drift_workout_set_draft_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_set_draft_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/save_workout_set_draft_use_case.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_initial_params.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_navigator.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_view_model.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_navigator.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_view_model.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_weight_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_repetitions_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_next_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/open_exercise_video_url_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/list_workouts_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/select_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/record_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_metadata_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/replace_workout_plan_use_case.dart';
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
import 'package:fitai/features/workouts/domain/use_cases/can_replace_workout_exercise_use_case.dart';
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
  getIt.registerFactory<CanReplaceWorkoutExerciseUseCase>(CanReplaceWorkoutExerciseUseCase.new);
  if (!getIt.isRegistered<ExerciseVideoCache>()) {
    getIt.registerLazySingleton<ExerciseVideoCache>(ExerciseVideoCache.new);
  }
  if (!getIt.isRegistered<ExerciseVideoWarmup>()) {
    getIt.registerLazySingleton<ExerciseVideoWarmup>(() => ExerciseVideoWarmup(getIt()));
  }
  if (!getIt.isRegistered<ActivateWorkoutSetUseCase>()) {
    getIt.registerFactory<ActivateWorkoutSetUseCase>(() => ActivateWorkoutSetUseCase(getIt()));
  }
  if (!getIt.isRegistered<RestoreWorkoutProgressUseCase>()) {
    getIt.registerFactory<RestoreWorkoutProgressUseCase>(() => RestoreWorkoutProgressUseCase(getIt()));
  }
  if (!getIt.isRegistered<CompleteWorkoutSetUseCase>()) {
    getIt.registerFactory<CompleteWorkoutSetUseCase>(() => CompleteWorkoutSetUseCase(getIt(), getIt(), getIt(), getIt()));
  }
  if (!getIt.isRegistered<WorkoutSetDraftRepository>()) {
    getIt.registerLazySingleton<WorkoutSetDraftRepository>(() => DriftWorkoutSetDraftRepository(getIt(), getIt()));
  }
  if (!getIt.isRegistered<SaveWorkoutSetDraftUseCase>()) {
    getIt.registerFactory<SaveWorkoutSetDraftUseCase>(() => SaveWorkoutSetDraftUseCase(getIt()));
  }
  if (!getIt.isRegistered<WatchSync>()) {
    getIt.registerFactory<WatchSync>(() => WatchSync(getIt()));
  }
  if (!getIt.isRegistered<ChangeWorkoutSetWeightUseCase>()) {
    getIt.registerFactory<ChangeWorkoutSetWeightUseCase>(
      ChangeWorkoutSetWeightUseCase.new,
    );
  }
  if (!getIt.isRegistered<ChangeWorkoutSetRepetitionsUseCase>()) {
    getIt.registerFactory<ChangeWorkoutSetRepetitionsUseCase>(
      ChangeWorkoutSetRepetitionsUseCase.new,
    );
  }
  if (!getIt.isRegistered<ResolveNextWorkoutExerciseUseCase>()) {
    getIt.registerFactory<ResolveNextWorkoutExerciseUseCase>(
      ResolveNextWorkoutExerciseUseCase.new,
    );
  }
  if (!getIt.isRegistered<LogWorkoutSetUseCase>()) {
    getIt.registerFactory<LogWorkoutSetUseCase>(
      () => LogWorkoutSetUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<ResolveWorkoutProgressUseCase>()) {
    getIt.registerFactory<ResolveWorkoutProgressUseCase>(
      ResolveWorkoutProgressUseCase.new,
    );
  }
  if (!getIt.isRegistered<OpenExerciseVideoUrlUseCase>()) {
    getIt.registerFactory<OpenExerciseVideoUrlUseCase>(
      () => OpenExerciseVideoUrlUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetExerciseByIdUseCase>()) {
    getIt.registerFactory<GetExerciseByIdUseCase>(
      () => GetExerciseByIdUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<ListWorkoutsUseCase>()) {
    getIt.registerFactory<ListWorkoutsUseCase>(
      () => ListWorkoutsUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetWorkoutByIdUseCase>()) {
    getIt.registerFactory<GetWorkoutByIdUseCase>(
      () => GetWorkoutByIdUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<CreateWorkoutUseCase>()) {
    getIt.registerFactory<CreateWorkoutUseCase>(
      () => CreateWorkoutUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<StartWorkoutByIdUseCase>()) {
    getIt.registerFactory<StartWorkoutByIdUseCase>(
      () => StartWorkoutByIdUseCase(getIt(), getIt()),
    );
  }
  if (!getIt.isRegistered<SelectWorkoutExerciseUseCase>()) {
    getIt.registerFactory<SelectWorkoutExerciseUseCase>(
      () => SelectWorkoutExerciseUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<RecordWorkoutSetUseCase>()) {
    getIt.registerFactory<RecordWorkoutSetUseCase>(
      () => RecordWorkoutSetUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<UpdateWorkoutSetUseCase>()) {
    getIt.registerFactory<UpdateWorkoutSetUseCase>(
      () => UpdateWorkoutSetUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<DeleteWorkoutSetUseCase>()) {
    getIt.registerFactory<DeleteWorkoutSetUseCase>(
      () => DeleteWorkoutSetUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<FinishWorkoutUseCase>()) {
    getIt.registerFactory<FinishWorkoutUseCase>(
      () => FinishWorkoutUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<UpdateWorkoutMetadataUseCase>()) {
    getIt.registerFactory<UpdateWorkoutMetadataUseCase>(
      () => UpdateWorkoutMetadataUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<DeleteWorkoutUseCase>()) {
    getIt.registerFactory<DeleteWorkoutUseCase>(
      () => DeleteWorkoutUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<ReplaceWorkoutPlanUseCase>()) {
    getIt.registerFactory<ReplaceWorkoutPlanUseCase>(
      () => ReplaceWorkoutPlanUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<CorrectWorkoutFinishTimeUseCase>()) {
    getIt.registerFactory<CorrectWorkoutFinishTimeUseCase>(
      () => CorrectWorkoutFinishTimeUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<UpdateWorkoutExecutionNotesUseCase>()) {
    getIt.registerFactory<UpdateWorkoutExecutionNotesUseCase>(
      () => UpdateWorkoutExecutionNotesUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<SkipWorkoutExerciseUseCase>()) {
    getIt.registerFactory<SkipWorkoutExerciseUseCase>(
      () => SkipWorkoutExerciseUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<CorrectSkippedWorkoutExerciseUseCase>()) {
    getIt.registerFactory<CorrectSkippedWorkoutExerciseUseCase>(
      () => CorrectSkippedWorkoutExerciseUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<CancelWorkoutExerciseSelectionUseCase>()) {
    getIt.registerFactory<CancelWorkoutExerciseSelectionUseCase>(
      () => CancelWorkoutExerciseSelectionUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<ChangeSelectedWorkoutExerciseUseCase>()) {
    getIt.registerFactory<ChangeSelectedWorkoutExerciseUseCase>(
      () => ChangeSelectedWorkoutExerciseUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetWorkoutCompletionPreviewUseCase>()) {
    getIt.registerFactory<GetWorkoutCompletionPreviewUseCase>(
      () => GetWorkoutCompletionPreviewUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<ReorderWorkoutExercisesUseCase>()) {
    getIt.registerFactory<ReorderWorkoutExercisesUseCase>(() => ReorderWorkoutExercisesUseCase(getIt()));
  }
  if (!getIt.isRegistered<WorkoutReorderNavigator>()) {
    getIt.registerFactory<WorkoutReorderNavigator>(() => WorkoutReorderNavigator(getIt()));
  }
  if (!getIt.isRegistered<WorkoutReorderViewState>()) {
    getIt.registerFactoryParam<WorkoutReorderViewState, WorkoutReorderInitialParams, dynamic>(
      (params, _) => WorkoutReorderPresentationViewState.initial(params),
    );
  }
  if (!getIt.isRegistered<WorkoutReorderViewModel>()) {
    getIt.registerFactoryParam<WorkoutReorderViewModel, WorkoutReorderInitialParams, dynamic>(
      (params, _) => WorkoutReorderViewModel(getIt(param1: params), params, getIt(), getIt()),
    );
  }
  if (!getIt.isRegistered<WorkoutReplaceExerciseNavigator>()) {
    getIt.registerFactory<WorkoutReplaceExerciseNavigator>(() => WorkoutReplaceExerciseNavigator(getIt()));
  }
  if (!getIt.isRegistered<WorkoutReplaceExerciseViewState>()) {
    getIt.registerFactoryParam<WorkoutReplaceExerciseViewState, WorkoutReplaceExerciseInitialParams, dynamic>(
      (params, _) => WorkoutReplaceExercisePresentationViewState.initial(params));
  }
  if (!getIt.isRegistered<WorkoutReplaceExerciseViewModel>()) {
    getIt.registerFactoryParam<WorkoutReplaceExerciseViewModel, WorkoutReplaceExerciseInitialParams, dynamic>(
      (params, _) => WorkoutReplaceExerciseViewModel(getIt(param1: params), params, getIt(), getIt(), getIt(), getIt(), getIt()));
  }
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
      () => LoadWorkoutOverviewUseCase(getIt()),
    )
    ..registerFactory<StartWorkoutUseCase>(
      () => StartWorkoutUseCase(getIt(), getIt()),
    )
    ..registerFactory<OpenExerciseVideoUseCase>(
      () => OpenExerciseVideoUseCase(getIt()),
    )
    ..registerFactory<WorkoutOverviewNavigator>(
      () => WorkoutOverviewNavigator(getIt()),
    )
    ..registerFactory<WorkoutNavigator>(() => WorkoutNavigator(getIt()))
    ..registerFactory<WorkoutJournalNavigator>(() => WorkoutJournalNavigator(getIt()))
    ..registerFactory<WorkoutJournalDetailsNavigator>(() => WorkoutJournalDetailsNavigator(getIt()))
    ..registerFactoryParam<WorkoutJournalViewState, WorkoutJournalInitialParams, dynamic>(
      (params, _) => WorkoutJournalPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutJournalDetailsViewState, WorkoutJournalDetailsInitialParams, dynamic>(
      (params, _) => WorkoutJournalDetailsPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutOverviewViewState, WorkoutOverviewInitialParams, dynamic>(
      (params, _) => WorkoutOverviewPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutViewState, WorkoutInitialParams, dynamic>(
      (params, _) => WorkoutPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutJournalViewModel, WorkoutJournalInitialParams, dynamic>(
      (params, _) => WorkoutJournalViewModel(getIt(param1: params), getIt(), getIt(), getIt()),
    )
    ..registerFactoryParam<WorkoutJournalDetailsViewModel, WorkoutJournalDetailsInitialParams, dynamic>(
      (params, _) => WorkoutJournalDetailsViewModel(getIt(param1: params), params, getIt(), getIt()),
    )
    ..registerFactoryParam<WorkoutOverviewViewModel, WorkoutOverviewInitialParams, dynamic>(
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
      ),
    )
    ..registerFactoryParam<WorkoutViewModel, WorkoutInitialParams, dynamic>(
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
      ),
    );
}
