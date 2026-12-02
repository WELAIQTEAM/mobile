import 'package:flutter/widgets.dart';

import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/settings/profile_confirmation_sheet.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';

class ProfileNavigator {
  const ProfileNavigator(this._navigator);
  final AppNavigator _navigator;

  void openSettings(ProfileSettingsInitialParams params) =>
      _navigator.push(ProfileSettingsRoute.path(params.section.slug), extra: params);
  Future<bool?> confirmSignOut() =>
      _navigator.showSheet<bool>((context) => showProfileConfirmation(context, ProfileConfirmation.logout));
  void showError(DisplayableError error) => _navigator.showError(error);

  void openWelcome({DisplayableError? afterSignOutError}) {
    _navigator.go(FirstOpenRoute.path, extra: const FirstOpenInitialParams());
    if (afterSignOutError != null && !afterSignOutError.cancelled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigator.showError(afterSignOutError));
    }
  }
}
