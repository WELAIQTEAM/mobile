import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';

class AllWorkoutsNavigator extends WorkoutJournalNavigator {
  const AllWorkoutsNavigator(this.navigator) : super(navigator);
  final AppNavigator navigator;
  Future<void> openCompleted(WorkoutHistory history, Workout? workout) => navigator.push<void>(
    WorkoutJournalDetailsRoute.path,
    extra: workout == null
        ? WorkoutJournalDetailsInitialParams.fromHistory(history)
        : WorkoutJournalDetailsInitialParams.fromWorkout(workout),
  );
  @override
  void close() => navigator.canPop ? navigator.pop() : navigator.go(ProgressRoute.path);
}
