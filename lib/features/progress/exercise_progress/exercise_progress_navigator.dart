import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';

class ExerciseProgressNavigator {
  const ExerciseProgressNavigator(this._navigator);
  final AppNavigator _navigator;

  void close() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(ProgressRoute.path, extra: const ProgressInitialParams());
    }
  }
}
