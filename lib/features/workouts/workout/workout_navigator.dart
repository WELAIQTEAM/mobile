import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

class WorkoutNavigator {
  const WorkoutNavigator(this._navigator);

  final AppNavigator _navigator;

  void closeWorkout() => _navigator.pop();

  void showError(DisplayableError error) => _navigator.showError(error);
}
