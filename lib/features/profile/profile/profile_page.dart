import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/features/profile/profile/profile_view_model.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget with HasInitialParams {
  const ProfilePage({super.key, required this.initialParams});

  @override
  final ProfileInitialParams initialParams;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with ViewModelStateMixinAuto<ProfileViewState, ProfileViewModel, ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return stateObserver(
      builder: (context, state) {
        final identity = state.identity;
        final uri = Uri.tryParse(identity?.photo ?? '');
        return ProfileLayout(
          name: identity?.name ?? 'Profile',
          photo: uri != null && uri.scheme == 'https' && uri.host.isNotEmpty ? NetworkImage(uri.toString()) : null,
          subtitle: state.profile == null ? null : state.units.weightLabel(state.profile!.weightKg),
          programs: state.programs.result ?? const [],
          emptyProgramTitle: state.programs.isFulfilled
              ? 'No active program'
              : state.programs.isRejected
              ? 'Program unavailable'
              : '—',
          onProgram: (program) => viewModel.openSettings(ProfileSection.program, program),
          unitSummary: state.units.summary,
          stats: state.stats,

          hasError: state.hasError,
          onRefresh: viewModel.load,
          signingOut: state.isSigningOut,
          onOpen: viewModel.openSettings,
          onSignOut: viewModel.requestSignOut,
        );
      },
    );
  }
}
