import 'package:fitai/core/domain/model/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';

class OnboardingNavigator {
  const OnboardingNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openHome() =>
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
}
