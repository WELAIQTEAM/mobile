import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:url_launcher/url_launcher.dart';

class NewProgramNavigator {
  const NewProgramNavigator(this._navigator);
  final AppNavigator _navigator;
  void back() => _navigator.pop();
  Future<bool> openChat() => launchUrl(Uri.https('chatgpt.com', '/'), mode: LaunchMode.externalApplication);
  void showError(String message) => _navigator.showError(DisplayableError(message: message));
}
