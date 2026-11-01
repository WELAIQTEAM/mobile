import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_initial_params.dart';

class WorkoutJournalDetailsNavigator {
  const WorkoutJournalDetailsNavigator(this._navigator);
  final AppNavigator _navigator;

  void close() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(WorkoutJournalRoute.path, extra: const WorkoutJournalInitialParams());
    }
  }
}
