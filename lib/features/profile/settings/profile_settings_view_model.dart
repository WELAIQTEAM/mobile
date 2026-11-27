import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/profile/settings/profile_settings_navigator.dart';
import 'package:fitai/features/profile/settings/profile_settings_presentation_view_state.dart';

class ProfileSettingsViewModel extends AppCubit<ProfileSettingsViewState> {
  ProfileSettingsViewModel(super.initialState, this._navigator);
  final ProfileSettingsNavigator _navigator;
  void back() => _navigator.back();
  Future<void> confirmDelete() => _navigator.showDeleteConfirmation();
}
