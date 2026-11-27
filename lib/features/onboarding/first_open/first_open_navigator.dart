import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';

class FirstOpenNavigator {
  const FirstOpenNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openAuth(AuthEntryAction action) =>
      _navigator.go(AuthEntryRoute.path, extra: AuthEntryInitialParams(action: action));
}
