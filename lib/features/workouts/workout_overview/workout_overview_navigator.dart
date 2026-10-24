import 'package:fitai/core/domain/model/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';

class WorkoutOverviewNavigator {
  const WorkoutOverviewNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void close() => _navigator.pop();
}
