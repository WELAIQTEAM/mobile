import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';

class ProgressNavigator {
  const ProgressNavigator(this._navigator);
  final AppNavigator _navigator;

  void openExercise(ExerciseProgressInitialParams params) => _navigator.push(ExerciseProgressRoute.path, extra: params);
}
