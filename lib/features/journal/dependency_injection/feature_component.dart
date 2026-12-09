import 'package:fitai/features/journal/all_workouts/all_workouts_initial_params.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_presentation_view_state.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_navigator.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_view_model.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/journal/data/dio_workout_history_repository.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_navigator.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/details/workout_journal_details_view_model.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_view_model.dart';

import 'package:fitai/features/journal/list/calendar_reads.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';

void configureDependencies() {
  getIt
    ..registerLazySingleton<CalendarReads>(
      () => CalendarReads(
        getIt(),
        () => getIt<HomeReadSession>().reads,
        getIt(),
        () => getIt<ProgressReadSession>().reads.source.available(),
      ),
    )
    ..registerLazySingleton<WorkoutHistoryRepository>(() => DioWorkoutHistoryRepository(getIt()))
    ..registerFactory<LoadWorkoutHistoryUseCase>(() => LoadWorkoutHistoryUseCase(getIt()))
    ..registerFactory<AllWorkoutsNavigator>(() => AllWorkoutsNavigator(getIt()))
    ..registerFactory<WorkoutJournalNavigator>(() => WorkoutJournalNavigator(getIt()))
    ..registerFactory<WorkoutJournalDetailsNavigator>(() => WorkoutJournalDetailsNavigator(getIt()))
    ..registerFactoryParam<AllWorkoutsViewState, AllWorkoutsInitialParams, dynamic>(
      (params, _) => AllWorkoutsPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutJournalViewState, WorkoutJournalInitialParams, dynamic>(
      (params, _) => WorkoutJournalPresentationViewState.initial(params),
    )
    ..registerFactoryParam<WorkoutJournalDetailsViewState, WorkoutJournalDetailsInitialParams, dynamic>(
      (params, _) => WorkoutJournalDetailsPresentationViewState.initial(
        params,
        programs: getIt<HomeReadSession>().reads.programs?.data ?? const [],
      ),
    )
    ..registerFactoryParam<AllWorkoutsViewModel, AllWorkoutsInitialParams, dynamic>(
      (params, _) => AllWorkoutsViewModel(
        getIt(param1: params),
        getIt(),
        getIt(),
        getIt<HomeReadSession>().reads,
        getIt<ProgressReadSession>().reads,
      ),
    )
    ..registerFactoryParam<WorkoutJournalViewModel, WorkoutJournalInitialParams, dynamic>(
      (params, _) => WorkoutJournalViewModel(getIt(param1: params), getIt(), getIt(), getIt<HomeReadSession>().reads),
    )
    ..registerFactoryParam<WorkoutJournalDetailsViewModel, WorkoutJournalDetailsInitialParams, dynamic>(
      (params, _) => WorkoutJournalDetailsViewModel(
        getIt(param1: params),
        params,
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt<ProgressReadSession>().reads.invalidate,
      ),
    );
}
