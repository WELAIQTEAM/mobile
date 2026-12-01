import 'dart:async';

import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/presentation/create_workout_failure_displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter/material.dart' show DateUtils;

class HomeViewModel extends AppCubit<HomeViewState> with SubscriptionsMixin<HomeViewState> {
  HomeViewModel(
    super.initialState,
    this._navigator,
    this._reads,
    this._create,
    this._getWorkoutUseCase,
    this._loadExerciseProgressUseCase,
  );

  final HomeNavigator _navigator;
  final HomeReads _reads;
  final CreateWorkoutUseCase _create;
  final GetWorkoutByIdUseCase _getWorkoutUseCase;
  final LoadExerciseProgressUseCase _loadExerciseProgressUseCase;
  bool _watching = false;
  bool visible = true;
  Object? _activeFailure;
  Object? _historyFailure;
  Object? _liveFailure;
  final _requestedDetails = <(String, String)>{};
  int _loadGeneration = 0;

  HomePresentationViewState get _current => state as HomePresentationViewState;

  DateTime get today => DateTime.now();

  @override
  void onInit() => _load(force: false);

  Future<void> load() => _load(force: true);

  Future<void> _load({required bool force}) async {
    if (_reads.closed) return;
    if (!_watching) {
      _watching = true;
      this <<
          _reads.changes.listen(
            (_) {
              _applySnapshot();
              if (visible && _reads.needsRefresh) unawaited(_reads.load(today));
            },
            onDone: () {
              if (!isClosed) {
                _loadGeneration++;
                emit(HomePresentationViewState.initial(const HomeInitialParams()));
              }
            },
          );
    }
    _loadGeneration++;
    _requestedDetails.clear();
    final now = today;
    final pending = _reads.load(now, force: force);
    _applySnapshot(now: now, enrich: !force);
    final generation = _loadGeneration;
    await pending;
    if (force && visible && !isClosed && !_reads.closed && generation == _loadGeneration) {
      _enrichSections(_current);
    }
  }

  void _applySnapshot({DateTime? now, bool enrich = true}) {
    if (isClosed || _reads.closed) return;
    final date = now ?? today;
    final monday = DateTime(date.year, date.month, date.day - date.weekday + 1);
    final active = _reads.active;
    final history = _reads.history;
    final activeFailure = active?.failure;
    final historyFailure = history?.failure;
    if (activeFailure != null && !identical(activeFailure, _activeFailure)) {
      _showError(activeFailure.displayableError());
    }
    if (historyFailure != null && !identical(historyFailure, _historyFailure)) {
      _showError(historyFailure.displayableError());
    }
    final liveFailure = _reads.live.failure;
    if (liveFailure != null && !identical(liveFailure, _liveFailure)) _showError(liveFailure.displayableError());
    _liveFailure = liveFailure;
    _activeFailure = activeFailure;
    _historyFailure = historyFailure;
    final next = _current.copyWith(
      live: optionOf(_reads.liveWorkout),
      liveFailed: liveFailure != null,
      calendarStart: monday,
      selectedDate: DateUtils.isSameDay(state.calendarStart, monday) ? state.selectedDate : DateUtils.dateOnly(date),
      awaitingHistory: _reads.awaitingHistory,
      loadResult: _result(active?.data, activeFailure),
      historyResult: _result(history?.data, historyFailure),
    );
    if (now != null ||
        next.live != _current.live ||
        next.liveFailed != _current.liveFailed ||
        !identical(next.awaitingHistory, _current.awaitingHistory) ||
        next.loadResult != _current.loadResult ||
        next.historyResult != _current.historyResult) {
      if (enrich && visible) {
        _emitWorkoutSections(next);
      } else {
        emit(next);
      }
    }
  }

  FutureResult<Either<F, T>> _result<F, T>(T? data, F? failure) {
    if (data != null) return FutureResult.success(right(data));
    if (failure != null) return FutureResult.success(left(failure));
    return FutureResult<Either<F, T>>.pending();
  }

  void _showError(DisplayableError error) {
    if (visible && !error.cancelled) _navigator.showError(error);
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
            if (!isClosed) _showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(createResult: result));
        });
  }

  void openCompletedWorkout(String id) => _navigator.openCompletedWorkout(id);

  void openWorkout(String id) => _navigator.openWorkout(id);

  void resumeWorkout(Workout workout) => _navigator.resumeWorkout(workout);

  void seeMonth() {}

  void selectDate(DateTime date) => _emitWorkoutSections(_current.copyWith(selectedDate: date));

  void _emitWorkoutSections(HomePresentationViewState next) {
    emit(next);
    _enrichSections(next);
  }

  void _enrichSections(HomePresentationViewState next) {
    for (final workout in next.recommendedWorkouts) {
      final history = next.historyById[workout.id];
      if (history == null && workout.status == 'finished') continue;
      if (!_requestedDetails.add((workout.id, workout.status))) continue;
      if (history != null) {
        unawaited(_loadCompletedStats(history, _loadGeneration));
      } else if (workout is! Workout && workout.status != 'in_progress') {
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
