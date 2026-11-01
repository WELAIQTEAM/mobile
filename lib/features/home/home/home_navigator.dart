import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

class HomeNavigator {
  const HomeNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openCompletedWorkout(String id) => _navigator.push(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
  );

  void openWorkout(String id) {
    _navigator.push(
      WorkoutOverviewRoute.path,
      extra: WorkoutOverviewInitialParams(workoutId: id),
    );
  }
}
