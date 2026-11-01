import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

class ProfileNavigator {
  const ProfileNavigator(this._navigator);
  final AppNavigator _navigator;

  void showError(DisplayableError error) => _navigator.showError(error);
}
