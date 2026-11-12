import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

class WorkoutNavigator {
  const WorkoutNavigator(this._navigator);

  final AppNavigator _navigator;

  void openWorkoutDetails(String workoutId) {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(WorkoutOverviewRoute.path, extra: WorkoutOverviewInitialParams(workoutId: workoutId));
    }
  }

  void closeWorkout() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    }
  }

  void openCompletedWorkout(String workoutId) => _navigator.go(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: workoutId),
  );

  void showError(DisplayableError error) => _navigator.showError(error);
}
