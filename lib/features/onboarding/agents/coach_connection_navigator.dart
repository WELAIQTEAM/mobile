import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';

class CoachConnectionNavigator {
  const CoachConnectionNavigator(this.app);
  final AppNavigator app;
  void back() => app.pop();
  void signIn() => app.go(FirstOpenRoute.path, extra: const FirstOpenInitialParams());
}
