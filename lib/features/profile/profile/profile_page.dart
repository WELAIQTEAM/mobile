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
          subtitle: state.profile == null ? null : '${state.profile!.weightKg} kg',
          stats: state.stats,
          loading: state.isLoading,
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
