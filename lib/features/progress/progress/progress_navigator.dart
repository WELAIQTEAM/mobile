import 'package:fitai/features/journal/all_workouts/all_workouts_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';

class ProgressNavigator {
  const ProgressNavigator(this._navigator);
  final AppNavigator _navigator;

  void openAllExercises(AllExercisesInitialParams p) => _navigator.push(AllExercisesRoute.path, extra: p);
  void openMetric(MetricDetailInitialParams p) => _navigator.push(ProgressMetricRoute.path(p.measure.slug), extra: p);
  void openAllWorkouts(DateTime? date) =>
      _navigator.push(AllWorkoutsRoute.path, extra: AllWorkoutsInitialParams(date: date));
  void openHistory(DateTime? date) =>
      _navigator.push(WorkoutJournalRoute.path, extra: WorkoutJournalInitialParams(date: date));
  void showError(DisplayableError error) => _navigator.showError(error);
  void openExercise(ExerciseProgressInitialParams params) => _navigator.push(ExerciseProgressRoute.path, extra: params);
}
