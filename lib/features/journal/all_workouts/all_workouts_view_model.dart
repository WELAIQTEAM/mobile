import 'dart:async';
import 'package:flutter/material.dart' show DateUtils;
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_navigator.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_presentation_view_state.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

class AllWorkoutsViewModel extends AppCubit<AllWorkoutsViewState> {
  AllWorkoutsViewModel(super.initialState, this._navigator, this._historyUseCase, this._homeUseCase, this._reads);
  final AllWorkoutsNavigator _navigator;
  final LoadWorkoutHistoryUseCase _historyUseCase;
  final LoadHomeUseCase _homeUseCase;
  final ProgressReads _reads;
  AllWorkoutsPresentationViewState get _current => state as AllWorkoutsPresentationViewState;
  int _generation = 0;
  DateTime? _requested;
  @override
  void onInit() => _load(state.selectedDate);
  void back() => _navigator.close();
  Future<void> openWorkout(HistoryRow row) async {
    final source = _reads.source;
    await _navigator.openCompleted(row.history, row.workout.plan);
    if (!isClosed && !_reads.closed && source != _reads.source) await refresh();
  }

  Future<void> refresh() => _load(_requested ?? state.selectedDate, fresh: true);
  void changeMonth(int offset) {
    final d = _requested ?? state.selectedDate;
    final month = DateTime(d.year, d.month + offset);
    selectDate(DateUtils.isSameMonth(month, state.today) ? state.today : month);
  }

  Future<void> pickDate() async {
    final d = await _navigator.chooseDate(state.selectedDate);
    if (!isClosed && d != null) selectDate(d);
  }

  void selectDate(DateTime d) {
    if (DateUtils.isSameMonth(d, state.selectedDate) && state.month != null) {
      ++_generation;
      _requested = null;
      emit(_current.copyWith(date: d, failed: false));
    } else {
      _load(d);
    }
  }

  Future<void> _load(DateTime date, {bool fresh = false}) async {
    final version = ++_generation;
    _requested = date;
    bool current() => !isClosed && !_reads.closed && version == _generation;
    try {
      final (plans, history) = await (
        _homeUseCase.loadMonth(date, includeFinished: true),
        () async {
          final cached = fresh ? null : await _reads.source.available();
          if (cached != null) return cached.history;
          final result = await _historyUseCase.loadRange(
            0,
            DateTime(date.year, date.month + 1).millisecondsSinceEpoch - 1,
          );
          return result.fold((e) => throw e.displayableError(), (v) => v);
        }(),
      ).wait;
      if (!current()) return;
      final workouts = plans.fold((e) => throw e.displayableError(), (v) => v.workouts);
      emit(_current.copyWith(date: date, month: HistoryMonth.fromWorkouts(date, history, workouts), failed: false));
      _requested = null;
    } catch (error) {
      if (!current()) return;
      final cause = switch (error) {
        ParallelWaitError(errors: (AsyncError? a, AsyncError? b)) => (a ?? b)?.error,
        _ => null,
      };
      final failure = cause ?? error;
      final message = failure is DisplayableError
          ? failure
          : const DisplayableError(message: 'Could not load workout history.');
      if (!message.cancelled) {
        emit(_current.copyWith(failed: true));
        _navigator.showError(message);
      }
    }
  }
}
