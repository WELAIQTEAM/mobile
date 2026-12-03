import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';

class FirstOpenNavigator {
  const FirstOpenNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openOnboarding({String? subject}) => _navigator.go(
    CoachSelectionRoute.path,
    extra: const CoachSelectionInitialParams(),
  );

  void openHome() => _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
}
