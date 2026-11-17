import 'package:fitai/core/navigation/app_navigator.dart';

class RestDurationNavigator {
  const RestDurationNavigator(this._navigator);

  final AppNavigator _navigator;

  void close(Duration duration) => _navigator.pop(duration);
}
