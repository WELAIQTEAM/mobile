import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/settings/profile_confirmation_sheet.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';

class ProfileNavigator {
  const ProfileNavigator(this._navigator);
  final AppNavigator _navigator;

  void openSettings(ProfileSettingsInitialParams params) =>
      _navigator.push(ProfileSettingsRoute.path(params.section.slug), extra: params);
  Future<bool?> confirmSignOut() =>
      _navigator.showSheet<bool>((context) => showProfileConfirmation(context, ProfileConfirmation.logout));
  void showError(DisplayableError error) => _navigator.showError(error);

  void openAuth() => _navigator.go(AuthEntryRoute.path, extra: const AuthEntryInitialParams());
}
