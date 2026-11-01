import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';

class WorkoutNavigator {
  const WorkoutNavigator(this._navigator);

  final AppNavigator _navigator;

  void closeWorkout() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    }
  }

  void showError(DisplayableError error) => _navigator.showError(error);
}
