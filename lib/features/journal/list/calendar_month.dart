import 'package:flutter/material.dart' show DateUtils;
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class CalendarMonth {
  const CalendarMonth(this.days, this.weeklyDone);
  final Map<int, List<CalendarWorkout>> days;
  final int weeklyDone;

  factory CalendarMonth.fromWorkouts({
    required DateTime first,
    required DateTime today,
    required List<WorkoutHistory> history,
    required List<WorkoutHistory> week,
    required List<Workout> plans,
    required Map<int, String> names,
  }) {
    final monday = DateTime(today.year, today.month, today.day - today.weekday + 1);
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
    return CalendarMonth(
      Map.unmodifiable({
        for (final e in days.entries) e.key: List<CalendarWorkout>.unmodifiable(e.value),
      }),
      weeklyDone,
    );
  }
}
