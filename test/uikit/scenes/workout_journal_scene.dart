import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/journal/list/workout_journal_page.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'workout_completion_scene.dart';

const journalSize = Size(393, 1945);

Future<Widget> workoutJournalScene(String back, String front, {ValueChanged<String>? onDetails}) async {
  await cacheMuscleSceneImages(back, front);
  final today = DateTime(2026, 11, 23);
  const legs = ['Cat-cow', 'Romanian deadlift', 'Goblet squat'];
  final sessions = [
    (20, 'Legs & glutes', 52, 4320, 15, 17, 8, legs),
    (18, 'Upper body push', 45, 2860, 18, 18, 7, ['Push-up', 'Dumbbell bench press', 'Shoulder press']),
    (16, 'Full body power', 55, 5120, 16, 16, 8, ['Deadlift', 'Front squat', 'Pull-up']),
    (13, 'Legs & glutes', 50, 4180, 17, 17, 8, legs),
  ];
  final workouts = <WorkoutHistory>[];
  for (final (day, title, minutes, volume, done, total, count, names) in sessions) {
    final date = DateTime(2026, 11, day);
    workouts.add(
      WorkoutHistory(
        id: 'nov-$day',
        title: title,
        startedAt: date,
        finishedAt: date.add(Duration(minutes: minutes)),
        exercises: [
          for (var i = 0; i < count; i++)
            WorkoutHistoryExercise(
              id: '$i',
              position: i,
              name: i < names.length ? names[i] : 'Exercise $i',
              outcome: WorkoutHistoryExerciseOutcome.performed,
              muscles: const [
                ExerciseMuscle(muscleId: 1, profileKind: 'primary', displayPercentage: 60),
                ExerciseMuscle(muscleId: 2, profileKind: 'primary', displayPercentage: 40),
              ],
              sets: [
                for (var j = i; j < total; j += count)
                  WorkoutHistorySet(
                    id: '$j',
                    outcome: j < done ? WorkoutSetOutcome.performed : WorkoutSetOutcome.skipped,
                    weightKg: volume ~/ done + (j < volume % done ? 1 : 0),
                    repetitions: 1,
                  ),
              ],
            ),
        ],
      ),
    );
  }
  for (var day = 17; day > 0; day--) {
    final date = DateTime(2026, 10, day);
    workouts.add(
      WorkoutHistory(
        id: 'oct-$day',
        title: 'Workout',
        startedAt: date,
        finishedAt: date.add(const Duration(minutes: 137)),
        exercises: [
          WorkoutHistoryExercise(
            id: 'exercise',
            outcome: WorkoutHistoryExerciseOutcome.performed,
            sets: [
              WorkoutHistorySet(
                id: 'set',
                outcome: WorkoutSetOutcome.performed,
                weightKg: day == 1 ? 320 : 100,
                repetitions: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }
  var state = WorkoutJournalPresentationViewState(
    today: today,
    selectedDate: today,
    workouts: workouts,
    personalRecords: 9,
    loadStatus: const FutureResult.success(null),
  );
  return StatefulBuilder(
    builder: (context, update) => Stack(
      fit: StackFit.expand,
      children: [
        MediaQuery(
          data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 90)),
          child: WorkoutJournalLayout(
            state: state,
            onRefresh: () async {},
            onDateSelected: (date) => update(() => state = state.copyWith(selectedDate: date)),
            onMonthChanged: (offset) => update(
              () => state = state.copyWith(
                selectedDate: DateTime(state.selectedDate.year, state.selectedDate.month + offset),
              ),
            ),
            onYear: () {},
            onDetails: onDetails ?? (_) {},
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: UiKitBottomNavigation(
            selectedIndex: 1,
            onSelected: (_) {},
            destinations: const [
              UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
              UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
              UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
              UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
            ],
          ),
        ),
      ],
    ),
  );
}
