import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_page.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:flutter/material.dart';

const allWorkoutsSize = Size(393, 986);
Widget allWorkoutsScene({ValueChanged<String>? open}) {
  final today = DateTime(2024, 12, 10);
  final completed = <HistoryRow>[
    for (final (day, name, summary) in [
      (10, 'Legs & glutes', '52 min · 6,600 kg · 2 personal bests'),
      (9, 'Upper body', '45 min · 4,900 kg'),
      (4, 'Full body', '50 min · 5,800 kg'),
      (2, 'Legs & glutes', '48 min · 6,100 kg'),
    ])
      (
        date: DateTime(2024, 12, day),
        history: WorkoutHistory(
          templateId: 't',
          id: 'w$day',
          title: name,
          startedAt: DateTime(2024, 12, day),
          finishedAt: DateTime(2024, 12, day),
          exercises: const [],
        ),
        workout: (id: 'w$day', done: true, plan: null, title: name, summary: summary, muscles: []),
      ),
  ];
  final days = <int, List<CalendarWorkout>>{
    for (final row in completed) row.date.day: [row.workout],
    for (final d in [12, 14, 17, 19, 21, 24, 26, 28, 31])
      d: [(id: 'w$d', done: false, plan: null, title: 'Planned', summary: '', muscles: [])],
  };
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
      child: AllWorkoutsLayout(
        state: AllWorkoutsPresentationViewState(
          today: today,
          selectedDate: today,
          month: HistoryMonth(days: days, completed: completed, total: 13),
        ),
        onRefresh: () async {},
        onBack: () {},
        onWorkout: (row) => open?.call(row.workout.id),
        onMonthChanged: (_) {},
        onDateSelected: (_) {},
        onPickDate: () {},
      ),
    ),
  );
}
