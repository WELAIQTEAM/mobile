import 'package:flutter/material.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

import 'package:fitai/features/workouts/domain/model/workout.dart';

class WorkoutJournalNavigator {
  const WorkoutJournalNavigator(this._navigator);
  final AppNavigator _navigator;

  void close() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(HomeRoute.path);
    }
  }

  void showError(DisplayableError error) => _navigator.showError(error);

  Future<DateTime?> chooseDate(DateTime selected) => _navigator.showSheet(
    (context) => showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    ),
  );

  Future<void> openDetails(String id) => _navigator.push<void>(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
  );

  Future<void> resumeWorkout(Workout workout) => _navigator.push<void>(
    WorkoutRoute.path,
    extra: WorkoutInitialParams(workoutId: workout.id, workoutTitle: workout.title),
  );

  Future<void> openPlan(String id, Workout? workout) => _navigator.push<void>(
    WorkoutOverviewRoute.path,
    extra: workout == null
        ? WorkoutOverviewInitialParams(workoutId: id)
        : WorkoutOverviewInitialParams.fromWorkout(workout),
  );
}
