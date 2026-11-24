import 'dart:async';

import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/presentation/create_workout_failure_displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter/material.dart' show DateUtils;

class HomeViewModel extends AppCubit<HomeViewState> {
  HomeViewModel(
    super.initialState,
    this._navigator,
    this._loadHome,
    this._create,
    this._getWorkoutUseCase,
    this._loadExerciseProgressUseCase,
    this._loadWorkoutHistoryUseCase,
  );

  final HomeNavigator _navigator;
  final LoadHomeUseCase _loadHome;
  final CreateWorkoutUseCase _create;
  final GetWorkoutByIdUseCase _getWorkoutUseCase;
  final LoadExerciseProgressUseCase _loadExerciseProgressUseCase;
  final LoadWorkoutHistoryUseCase _loadWorkoutHistoryUseCase;
  final _requestedDetails = <(String, String)>{};
  int _loadGeneration = 0;

  HomePresentationViewState get _current => state as HomePresentationViewState;

  DateTime get today => DateTime.now();

  @override
  void onInit() => load();

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _requestedDetails.clear();
    final now = today;
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    emit(
      _current.copyWith(
        calendarStart: monday,
        selectedDate: state.selectedDate.isBefore(monday) ? DateUtils.dateOnly(now) : state.selectedDate,
        loadResult: const FutureResult.pending(),
        historyResult: const FutureResult.pending(),
        completedStats: const {},
        featuredExercises: const {},
      ),
    );
    bool current() => !isClosed && generation == _loadGeneration;
    await Future.wait([
      _loadHome
          .execute()
          .doOn(
            fail: (failure) {
              if (current()) _navigator.showError(failure.displayableError());
            },
          )
          .observeStatusChanges((result) {
            if (current() && !result.isPending) _emitWorkoutSections(_current.copyWith(loadResult: result));
          }),
      _loadWorkoutHistoryUseCase
          .execute(fromDate: monday, toDate: now)
          .doOn(
            fail: (failure) {
              if (current() && failure.error.type != ApiErrorType.cancelled) {
                _navigator.showError(failure.displayableError());
              }
            },
          )
          .observeStatusChanges((result) {
            if (current() && !result.isPending) _emitWorkoutSections(_current.copyWith(historyResult: result));
          }),
    ]);
  }

  Future<void> createWorkout() async {
    if (_current.isCreating) return;
    await _create
        .execute()
        .doOn(
          success: (workout) {
            if (!isClosed) _navigator.openWorkout(workout.id);
          },
          fail: (failure) {
            if (!isClosed && failure.error.type != ApiErrorType.cancelled) {
              _navigator.showError(failure.displayableError());
            }
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(createResult: result));
        });
  }

  void openCompletedWorkout(String id) => _navigator.openCompletedWorkout(id);

  void openWorkout(String id) => _navigator.openWorkout(id);

  Future<void> showAllWorkouts() async {
    final workout = await _navigator.chooseWorkout(
      _current.workouts.where((w) => w.status != 'finished').toList(growable: false),
    );
    if (isClosed || workout == null) return;
    if (workout.status == 'finished') {
      openCompletedWorkout(workout.id);
    } else {
      openWorkout(workout.id);
    }
  }

  void selectDate(DateTime date) => _emitWorkoutSections(_current.copyWith(selectedDate: date));

  void _emitWorkoutSections(HomePresentationViewState next) {
    emit(next);
    for (final workout in next.recommendedWorkouts) {
      if (!_requestedDetails.add((workout.id, workout.status))) continue;
      final history = next.historyById[workout.id];
      if (history != null) {
        unawaited(_loadCompletedStats(history, _loadGeneration));
      } else if (workout is! Workout) {
        unawaited(_loadFeaturedExercises(workout, _loadGeneration));
      }
    }
  }

  Future<void> _loadFeaturedExercises(WorkoutSummary summary, int generation) async {
    await _getWorkoutUseCase
        .execute(summary.id)
        .doOn(
          success: (workout) {
            if (isClosed || generation != _loadGeneration || workout.id != summary.id || workout.plan.isEmpty) return;
            emit(
              _current.copyWith(
                featuredExercises: Map.unmodifiable({
                  ..._current.featuredExercises,
                  summary.id: List<HomeFeaturedExercise>.unmodifiable(homeFeaturedExercises(summary, workout)),
                }),
              ),
            );
          },
          // Plan targets enrich an already usable card. Refresh retries alongside the main list.
          fail: (_) {},
        );
  }

  Future<void> _loadCompletedStats(WorkoutHistory workout, int generation) async {
    final id = workout.id;
    final volume = workout.volumeKg ?? 0;
    void publish(int? personalBests) => emit(
      _current.copyWith(
        completedStats: Map.unmodifiable({
          ..._current.completedStats,
          id: (volume: volume, personalBests: personalBests),
        }),
      ),
    );
    publish(null);
    final exercises = {
      for (final e in workout.exercises)
        if (e.sets.any((s) => s.outcome == WorkoutSetOutcome.performed)) e.exerciseId,
    }.whereType<String>();
    var bests = 0;
    for (final exercise in exercises) {
      final result = await _loadExerciseProgressUseCase.execute(exercise, ProgressPeriod.allTime);
      if (isClosed || generation != _loadGeneration || result.isFailure) return;
      if (result.getSuccess()?.personalBest?.workoutId == id) bests++;
    }
    publish(bests);
  }
}
