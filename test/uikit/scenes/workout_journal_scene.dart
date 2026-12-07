import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/list/workout_journal_page.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:flutter/material.dart';

const journalSize = Size(393, 852);
const calendarScenarios = {
  'journal': 10,
  'calendar_done': 9,
  'calendar_empty': 8,
  'calendar_planned': 12,
  'calendar_future_empty': 13,
};
Widget workoutJournalScene({int selectedDay = 10, ValueChanged<CalendarWorkout>? onWorkout}) {
  final today = DateTime(2024, 12, 10);
  var state = WorkoutJournalPresentationViewState(
    today: today,
    selectedDate: DateTime(2024, 12, selectedDay),
    weeklyDone: 2,
    programLabel: 'Full body strength · Week 1 of 12',
    loadStatus: const FutureResult.success(null),
    days: {
      for (final day in [2, 4, 9])
        day: const [
          (
            id: 'done',
            title: 'Mobility flow',
            done: true,
            plan: null,
            summary: '25 min · 6 sets · bodyweight',
            muscles: [],
          ),
        ],
      10: const [
        (
          id: 'today',
          title: 'Legs & glutes',
          done: false,
          plan: null,
          summary: '50 min · 7 exercises',
          muscles: ['Glutes', 'Hamstrings', 'Quads', 'hips'],
        ),
      ],
      for (final day in [12, 14, 17, 19, 21, 24, 26, 28, 31])
        day: const [
          (
            id: 'planned',
            title: 'Upper body push',
            done: false,
            plan: null,
            summary: '45 min · 7 exercises',
            muscles: ['Chest', 'Shoulders', 'Triceps'],
          ),
        ],
    },
  );
  return StatefulBuilder(
    builder: (context, update) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
      child: WorkoutJournalLayout(
        state: state,
        onRefresh: () async {},
        onBack: () {},
        onPickDate: () {},
        onDateSelected: (date) => update(() => state = state.copyWith(selectedDate: date)),
        onMonthChanged: (offset) => update(
          () => state = state.copyWith(
            selectedDate: DateTime(state.selectedDate.year, state.selectedDate.month + offset),
            days: const {},
          ),
        ),
        onWorkout: onWorkout ?? (_) {},
      ),
    ),
  );
}
