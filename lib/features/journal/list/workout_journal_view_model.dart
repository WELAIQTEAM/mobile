import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/journal/list/calendar_month.dart';
import 'package:fitai/features/journal/list/calendar_reads.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';

class WorkoutJournalViewModel extends AppCubit<WorkoutJournalViewState> {
  WorkoutJournalViewModel(super.initialState, this._navigator, this._reads, this._home);
  final WorkoutJournalNavigator _navigator;
  final CalendarReads _reads;
  final HomeReads _home;
  int _version = 0;
  Object? _openingWorkout;
  WorkoutJournalPresentationViewState get _current => state as WorkoutJournalPresentationViewState;

  @override
  void onInit() => _load();

  Future<void> load() => _load(force: true);

  Future<void> _load({bool force = false}) async {
    if (_home.closed) return;
    final version = ++_version;
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(state.selectedDate.year, state.selectedDate.month);
    final read = _reads.month(first, today, refresh: force);
    void show(CalendarMonth month) => emit(
      _current.copyWith(
        today: today,
        days: month.days,
        weeklyDone: month.weeklyDone,
      ),
    );
    final cached = read.data;
    if (cached != null) {
      show(cached);
    } else if (DateUtils.isSameMonth(first, today) && _home.day == today && !force) {
      final history = _home.history?.data ?? const [];
      show(
        CalendarMonth.fromWorkouts(
          first: first,
          today: today,
          history: history,
          week: history,
          plans: _home.active?.data?.workouts ?? const [],
          names: const {},
        ),
      );
    }
    bool current() => safeCall(_version) == version && !_home.closed;
    Future<void> fetch() async {
      await read.read(force: force);
      if (!current()) return;
      if (read.failure case final failure?) throw failure;
      if (read.data case final month?) show(month);
    }

    try {
      await fetch().observeStatusChanges((status) {
        if (current()) emit(_current.copyWith(loadStatus: status));
      });
    } on DisplayableError catch (error) {
      if (current() && !error.cancelled) _navigator.showError(error);
    }
  }

  void selectDate(DateTime date) {
    if (DateUtils.isSameDay(date, state.selectedDate)) return;
    _openingWorkout = null;
    final changed = !DateUtils.isSameMonth(state.selectedDate, date);
    emit(_current.copyWith(selectedDate: date));
    if (changed) _load();
  }

  void changeMonth(int offset) => selectDate(DateTime(state.selectedDate.year, state.selectedDate.month + offset));
  Future<void> pickDate() async {
    final date = await _navigator.chooseDate(state.selectedDate);
    if (date != null) safeCall(this)?.selectDate(date);
  }

  Future<void> openWorkout(CalendarWorkout workout) async {
    if (_openingWorkout != null || safeCall(_home)?.closed != false) return;
    final request = Object();
    _openingWorkout = request;
    final date = state.selectedDate;
    bool current() => identical(_openingWorkout, request) && safeCall(_home)?.closed == false;
    try {
      if (workout.done) {
        await _navigator.openDetails(workout.id);
      } else if (_home.liveWorkout case final session? when session.matches(workout.id)) {
        await _navigator.resumeWorkout(session.workout);
      } else {
        final plan = workout.plan;
        if (plan == null || plan.programId == null) return;
        final result = await _home.templateFor(plan.programId!, plan.id, date);
        if (!current()) return;
        await result.fold(
          (failure) async => _navigator.showError(failure.displayableError()),
          (template) => _navigator.openPlan(template.id, template.forDisplay(day: date)),
        );
      }
      if (current()) await _load();
    } finally {
      if (identical(_openingWorkout, request)) _openingWorkout = null;
    }
  }

  void navigateBack() => _navigator.close();
}
