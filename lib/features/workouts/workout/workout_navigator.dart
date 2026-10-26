import 'package:fitai/core/navigation/app_navigator.dart';

class WorkoutNavigator {
  const WorkoutNavigator(this._navigator);

  final AppNavigator _navigator;

  void closeWorkout() => _navigator.pop();
}
