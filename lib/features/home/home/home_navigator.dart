import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';

import 'package:fitai/features/home/new_program/new_program_initial_params.dart';

class HomeNavigator {
  const HomeNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void addProgram() => _navigator.push(NewProgramRoute.path, extra: const NewProgramInitialParams());

  void openCalendar(WorkoutJournalInitialParams params) => _navigator.push(WorkoutJournalRoute.path, extra: params);

  void openCompletedWorkout(String id) => _navigator.push(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
  );

  void resumeWorkout(Workout workout) => _navigator.push(
    WorkoutRoute.path,
    extra: WorkoutInitialParams(workoutId: workout.id, workoutTitle: workout.title),
  );

  void openWorkout(Workout workout, {DateTime? date}) {
    _navigator.push(
      WorkoutOverviewRoute.path,
      extra: WorkoutOverviewInitialParams.fromWorkout(workout, previewDate: date),
    );
  }
}
