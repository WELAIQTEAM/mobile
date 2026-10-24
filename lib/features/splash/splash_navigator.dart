import 'package:fitai/core/domain/model/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';

class SplashNavigator {
  const SplashNavigator(this._appNavigator);

  final AppNavigator _appNavigator;

  void showError(DisplayableError error) {
    _appNavigator.showError(error);
  }

  void openHome() =>
      _appNavigator.go(HomeRoute.path, extra: const HomeInitialParams());

  void openOnboarding({String? subject}) => _appNavigator.go(
    OnboardingRoute.path,
    extra: OnboardingInitialParams(subject: subject),
  );

  void openFirstOpen() => _appNavigator.go(
    FirstOpenRoute.path,
    extra: const FirstOpenInitialParams(),
  );

  void openAuth() => _appNavigator.go(
    AuthEntryRoute.path,
    extra: const AuthEntryInitialParams(),
  );
}
