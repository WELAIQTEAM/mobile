import 'package:flutter/material.dart' show DateUtils;
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class WorkoutJournalViewModel extends AppCubit<WorkoutJournalViewState> {
  WorkoutJournalViewModel(
    super.initialState,
    this._navigator,
    this._historyUseCase,
    this._plansUseCase,
    this._musclesUseCase,
  );
  final WorkoutJournalNavigator _navigator;
  final LoadWorkoutHistoryUseCase _historyUseCase;
  final LoadHomeUseCase _plansUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;
  int _version = 0;
  WorkoutJournalPresentationViewState get _current => state as WorkoutJournalPresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    final version = ++_version;
    final date = state.selectedDate;
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(date.year, date.month);
    final last = DateTime(date.year, date.month + 1, 0);
    final monday = DateTime(today.year, today.month, today.day - today.weekday + 1);
    final currentMonth = DateUtils.isSameMonth(first, today);
    Future<void> fetch() async {
      final (historyResult, plansResult, muscles, weekResult) = await (
        _historyUseCase.execute(fromDate: currentMonth && monday.isBefore(first) ? monday : first, toDate: last),
        _plansUseCase.loadMonth(first),
        _musclesUseCase.execute(),
        currentMonth ? Future.value(null) : _historyUseCase.execute(fromDate: monday, toDate: today),
      ).wait;
      if (isClosed || version != _version) return;
      final history = historyResult.fold((f) => throw f.displayableError(), (rows) => rows);
      final week = weekResult?.fold((f) => throw f.displayableError(), (rows) => rows) ?? history;
      final plans = plansResult.fold((f) => throw f.displayableError(), (content) => content.workouts);
      final names = <int, String>{for (final muscle in muscles.getSuccess() ?? []) muscle.id: muscle.name};
      final days = <int, List<CalendarWorkout>>{};
      final finished = {for (final w in history) w.id};
      for (final w in history) {
        final day = w.startedAt.toLocal();
        if (!DateUtils.isSameMonth(day, first)) continue;
        final count = w.exercises.expand((e) => e.sets).where((s) => s.outcome == WorkoutSetOutcome.performed).length;
        final summary = [
          '${w.duration.inMinutes} min',
          '$count ${count == 1 ? 'set' : 'sets'}',
          if (w.volumeKg case final kg? when kg > 0) '${journalMetricNumber(kg)} kg',
        ].join(' · ');
        (days[day.day] ??= []).add((
          id: w.id,
          title: w.title,
          done: true,
          plan: null,
          summary: summary,
          muscles: const [],
        ));
      }
      for (final w in plans) {
        final day = w.scheduledDate;
        if (finished.contains(w.id) || day == null || day.isBefore(today) || !DateUtils.isSameMonth(day, first)) {
          continue;
        }
        final n = w.exercises.length;
        (days[day.day] ??= []).add((
          id: w.id,
          title: w.title,
          done: false,
          plan: w,
          summary: '$n ${n == 1 ? 'exercise' : 'exercises'}',
          muscles: [
            for (final id in w.muscleIdsByEngagement) ?names[id],
          ],
        ));
      }
      final sundayEnd = DateTime(monday.year, monday.month, monday.day + 7);
      final weeklyDone = week.where((w) => !w.startedAt.isBefore(monday) && w.startedAt.isBefore(sundayEnd)).length;
      emit(
        _current.copyWith(
          today: today,
          days: Map.unmodifiable({for (final e in days.entries) e.key: List<CalendarWorkout>.unmodifiable(e.value)}),
          weeklyDone: weeklyDone,
        ),
      );
    }

    try {
      await fetch().observeStatusChanges((s) {
        if (!isClosed && version == _version) emit(_current.copyWith(loadStatus: s));
      });
    } catch (error) {
      if (isClosed || version != _version) return;
      final message = error is DisplayableError
          ? error
          : const DisplayableError(message: 'Не удалось загрузить календарь.');
      if (!message.cancelled) _navigator.showError(message);
    }
  }

  void selectDate(DateTime date) {
    if (DateUtils.isSameDay(date, state.selectedDate)) return;
    final changed = !DateUtils.isSameMonth(state.selectedDate, date);
    emit(_current.copyWith(selectedDate: date, days: changed ? const {} : null));
    if (changed) load();
  }

  void changeMonth(int offset) => selectDate(DateTime(state.selectedDate.year, state.selectedDate.month + offset));
  Future<void> pickDate() async {
    final date = await _navigator.chooseDate(state.selectedDate);
    if (!isClosed && date != null) selectDate(date);
  }

  Future<void> openWorkout(CalendarWorkout workout) async {
    if (workout.done) {
      await _navigator.openDetails(workout.id);
    } else {
      await _navigator.openPlan(workout.id, workout.plan);
    }
    if (!isClosed) await load();
  }

  void navigateBack() => _navigator.close();
}
