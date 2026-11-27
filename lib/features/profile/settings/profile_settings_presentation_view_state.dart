import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';

abstract interface class ProfileSettingsViewState {
  ProfileSettingsInitialParams get params;
}

class ProfileSettingsPresentationViewState implements ProfileSettingsViewState {
  const ProfileSettingsPresentationViewState.initial(this.params);
  @override
  final ProfileSettingsInitialParams params;
}
