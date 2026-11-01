import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';

class WorkoutJournalNavigator {
  const WorkoutJournalNavigator(this._navigator);
  final AppNavigator _navigator;

  void openDetails(String id) => _navigator.push(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
  );
}
