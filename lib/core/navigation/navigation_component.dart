import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';

void configureNavigationDependencies() {
  getIt.registerLazySingleton<AppNavigator>(() => AppNavigator(getIt()));
}
