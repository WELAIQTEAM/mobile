import 'dart:async';

import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';

import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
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
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter/material.dart' show DateUtils;

class HomeViewModel extends AppCubit<HomeViewState> with SubscriptionsMixin<HomeViewState> {
  HomeViewModel(
    super.initialState,
    this._navigator,
    this._reads,
    this._createWorkoutUseCase,
    this._loadExerciseProgressUseCase, [
    this._prefetchProgress,
    this._prefetchCalendar,
  ]);

  final HomeNavigator _navigator;
  final HomeReads _reads;
  final CreateWorkoutUseCase _createWorkoutUseCase;
  final LoadExerciseProgressUseCase _loadExerciseProgressUseCase;
  final void Function()? _prefetchProgress;
  final void Function()? _prefetchCalendar;
  bool _watching = false;
  bool visible = true;
  Object? _availableFailure;
  Object? _activeFailure;
  Object? _historyFailure;
  Object? _programFailure;
  Object? _liveFailure;
  final _requestedStats = <String>{};
  int _loadGeneration = 0;

  HomePresentationViewState get _current => state as HomePresentationViewState;

  DateTime get today => DateTime.now();

  @override
  void onInit() {
    unawaited(_load(force: false));
    _prefetchProgress?.call();
  }

  Future<void> load() => _load(force: true);

  Future<void> _load({required bool force}) async {
    if (_reads.closed) return;
    if (!_watching) {
      _watching = true;
      this <<
          _reads.changes.listen(
            (_) => _applySnapshot(),
            onDone: () {
              if (!isClosed) {
                _loadGeneration++;
                emit(HomePresentationViewState.initial(const HomeInitialParams()));
              }
            },
          );
    }
    _loadGeneration++;
    _requestedStats.clear();
    final now = today;
    final pending = _reads.load(now, force: force);
    _applySnapshot(now: now, enrich: !force);
    final generation = _loadGeneration;
    await pending;
    if (visible && !isClosed && !_reads.closed && generation == _loadGeneration) _prefetchCalendar?.call();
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
    final programFailure = _reads.programs?.failure;
    if (programFailure != null && !identical(programFailure, _programFailure)) {
      _showError(DisplayableError.fromCause(cause: programFailure, message: 'Could not load programs.'));
    }
    _programFailure = programFailure;
    final availableFailure = _reads.availableFailure;
    if (availableFailure != null && !identical(availableFailure, _availableFailure))
      _showError(availableFailure.displayableError());
    _availableFailure = availableFailure;
    final next = _current.copyWith(
      available: _reads.available,
      availableFailed: availableFailure != null,
      canLoadAvailable: _reads.canLoadAvailable,
      selectedProgramId: _reads.selectedProgramId,
      programs: optionOf(_reads.programs?.data),
      live: optionOf(_reads.liveWorkout),
      liveFailed: liveFailure != null,
      calendarStart: monday,
      selectedDate: DateUtils.isSameDay(state.calendarStart, monday) ? state.selectedDate : DateUtils.dateOnly(date),
      awaitingHistory: _reads.awaitingHistory,
      loadResult: _result(active?.data, activeFailure),
      historyResult: _result(history?.data, historyFailure),
    );
    if (now != null ||
        next.available != _current.available ||
        next.canLoadAvailable != _current.canLoadAvailable ||
        next.availableFailed != _current.availableFailed ||
        next.programs != _current.programs ||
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
    final program = state.program;
    if (program == null) return;
    await _createWorkoutUseCase
        .execute(program.id)
        .doOn(
          success: (workout) {
            if (!isClosed) _navigator.openWorkout(workout);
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

  void openWorkout(Workout workout) => _navigator.openWorkout(workout);

  void resumeWorkout(Workout workout) => _navigator.resumeWorkout(workout);

  void selectProgram(String id) {
    unawaited(_reads.selectProgram(id));
    _applySnapshot(now: today);
  }

  Future<void> loadMoreAvailable({bool retry = false}) => _reads.loadMoreAvailable(retry: retry);

  void addProgram() => _navigator.addProgram();

  void seeMonth() => _navigator.openCalendar(WorkoutJournalInitialParams(program: state.program));

  void selectDate(DateTime date) => _emitWorkoutSections(_current.copyWith(selectedDate: date));

  void _emitWorkoutSections(HomePresentationViewState next) {
    emit(next);
    _enrichSections(next);
  }

  void _enrichSections(HomePresentationViewState next) {
    for (final workout in next.recommendedWorkouts) {
      final history = next.historyById[workout.id];
      if (history != null && _requestedStats.add(workout.id)) {
        unawaited(_loadCompletedStats(history, _loadGeneration));
      }
    }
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
