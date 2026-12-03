import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';

class AllExercisesNavigator {
  const AllExercisesNavigator(this._navigator);
  final AppNavigator _navigator;
  void close() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(ProgressRoute.path);
    }
  }

  void openExercise(ExerciseProgressInitialParams params) => _navigator.push(ExerciseProgressRoute.path, extra: params);
  void showError(DisplayableError error) => _navigator.showError(error);
}
