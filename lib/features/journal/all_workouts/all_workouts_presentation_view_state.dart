import 'package:flutter/material.dart' show DateUtils;
import 'package:fitai/features/journal/all_workouts/all_workouts_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';

typedef HistoryRow = ({DateTime date, CalendarWorkout workout, WorkoutHistory history});

class HistoryMonth {
  const HistoryMonth({required this.days, required this.completed, required this.total});
  final Map<int, List<CalendarWorkout>> days;
  final List<HistoryRow> completed;
  final int total;
  factory HistoryMonth.fromWorkouts(DateTime month, List<WorkoutHistory> history, List<Workout> plans) {
    final finished = {
      for (final w in plans)
        if (w.status == 'finished') w.id: w,
    };
    final end = DateTime(month.year, month.month + 1);
    final bestValues = <({String id, String unit}), num>{};
    final days = <int, List<CalendarWorkout>>{}, completed = <HistoryRow>[];
    final ids = <String>{};
    final sorted = history.where((w) => w.startedAt.isBefore(end)).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    for (final w in sorted) {
      final best = recordsForWorkout(w, bestValues).length;
      final date = w.startedAt.toLocal();
      if (!DateUtils.isSameMonth(date, month) || !ids.add(w.id)) continue;
      final summary = [
        '${w.duration.inMinutes} min',
        if (w.volumeKg case final kg?) '${journalMetricNumber(kg)} kg',
        if (best > 0) '$best personal best${best == 1 ? '' : 's'}',
      ].join(' · ');
      final CalendarWorkout row = (
        id: w.id,
        done: true,
        title: w.title,
        plan: finished[w.id],
        muscles: const [],
        summary: summary,
      );
      (days[date.day] ??= []).add(row);
      completed.add((date: date, workout: row, history: w));
    }
    for (final w in plans) {
      final date = w.scheduledDate;
      if (w.status == 'finished' || date == null || !DateUtils.isSameMonth(date, month)) continue;
      final key = w.status == 'template' ? '${date.toIso8601String()}/${w.id}' : w.id;
      if (!ids.add(key)) continue;
      (days[date.day] ??= []).add((id: w.id, done: false, title: w.title, plan: w, muscles: const [], summary: ''));
    }
    return HistoryMonth(
      days: Map.unmodifiable({for (final e in days.entries) e.key: List<CalendarWorkout>.unmodifiable(e.value)}),
      completed: List.unmodifiable(completed.reversed),
      total: ids.length,
    );
  }
}

abstract interface class AllWorkoutsViewState {
  DateTime get selectedDate;
  DateTime get today;
  HistoryMonth? get month;
  bool get failed;
}

class AllWorkoutsPresentationViewState implements AllWorkoutsViewState {
  const AllWorkoutsPresentationViewState({
    required this.today,
    required this.selectedDate,
    this.month,
    this.failed = false,
  });
  factory AllWorkoutsPresentationViewState.initial(AllWorkoutsInitialParams params) {
    final today = DateUtils.dateOnly(DateTime.now());
    return AllWorkoutsPresentationViewState(today: today, selectedDate: params.date ?? today);
  }
  @override
  final DateTime today, selectedDate;
  @override
  final HistoryMonth? month;
  @override
  final bool failed;
  AllWorkoutsPresentationViewState copyWith({DateTime? date, HistoryMonth? month, bool? failed}) =>
      AllWorkoutsPresentationViewState(
        today: DateUtils.dateOnly(DateTime.now()),
        selectedDate: date ?? selectedDate,
        month: month ?? this.month,
        failed: failed ?? this.failed,
      );
}
