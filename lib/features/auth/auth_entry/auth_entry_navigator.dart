import 'package:fitai/core/domain/model/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';

class AuthEntryNavigator {
  const AuthEntryNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openOnboarding({String? subject}) => _navigator.go(
    OnboardingRoute.path,
    extra: OnboardingInitialParams(subject: subject),
  );

  void openHome() =>
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
}
