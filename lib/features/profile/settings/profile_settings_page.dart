import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/settings/profile_settings_layout.dart';
import 'package:fitai/features/profile/settings/profile_settings_presentation_view_state.dart';
import 'package:fitai/features/profile/settings/profile_settings_view_model.dart';
import 'package:flutter/material.dart';

class ProfileSettingsPage extends StatefulWidget with HasInitialParams {
  const ProfileSettingsPage({super.key, required this.initialParams});
  @override
  final ProfileSettingsInitialParams initialParams;
  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage>
    with ViewModelStateMixinAuto<ProfileSettingsViewState, ProfileSettingsViewModel, ProfileSettingsPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final params = state.params, uri = Uri.tryParse(params.photo ?? '');
      return ProfileSettingsLayout(
        section: params.section,
        onBack: viewModel.back,
        units: state.units,
        onSelectUnit: state.savingUnits ? null : viewModel.selectUnit,
        onDelete: viewModel.confirmDelete,
        program: state.program,
        onRetryProgram: viewModel.loadProgram,
        name: params.name,
        photo: uri != null && uri.scheme == 'https' && uri.host.isNotEmpty ? NetworkImage(uri.toString()) : null,
        sex: params.profile?.gender,
        weight: params.profile == null ? null : state.units.weightLabel(params.profile!.weightKg),
      );
    },
  );
}
