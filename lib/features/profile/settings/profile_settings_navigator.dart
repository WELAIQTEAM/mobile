import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/profile/settings/profile_confirmation_sheet.dart';

class ProfileSettingsNavigator {
  const ProfileSettingsNavigator(this._app);
  final AppNavigator _app;
  void showError(DisplayableError error) => _app.showError(error);
  void back() {
    if (_app.canPop) {
      _app.pop();
    } else {
      _app.go(ProfileRoute.path);
    }
  }

  Future<void> showDeleteConfirmation() async {
    await _app.showSheet<bool>((context) => showProfileConfirmation(context, ProfileConfirmation.delete));
  }
}
