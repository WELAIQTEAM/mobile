import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: stateObserver(
        builder: (context, state) {
          final profile = state.profile;
          if (state.isLoading && profile == null) return const Center(child: CircularProgressIndicator());
          return RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(left: 20, top: 16, right: 20, bottom: MediaQuery.paddingOf(context).bottom + 24),
              children: [
                Text('Профиль', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                if (state.hasError && profile == null)
                  TextButton(onPressed: viewModel.load, child: const Text('Не удалось загрузить профиль. Повторить'))
                else if (profile != null)
                  FitCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _row('Вес', '${profile.weightKg} кг'),
                        if (profile.maxPushUps != null) _row('Отжимания', '${profile.maxPushUps}'),
                        if (profile.benchPressKg != null) _row('Жим лёжа', '${profile.benchPressKg} кг'),
                        if (profile.squatKg != null) _row('Приседания', '${profile.squatKg} кг'),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: FitColors.muted)),
        ),
        Text(value),
      ],
    ),
  );
}
