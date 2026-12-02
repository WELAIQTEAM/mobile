import 'package:flutter/material.dart';

import 'package:fitai/features/onboarding/first_open/first_open_layout.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/onboarding/first_open/first_open_view_model.dart';

class FirstOpenPage extends StatefulWidget with HasInitialParams {
  const FirstOpenPage({super.key, required this.initialParams});

  @override
  final FirstOpenInitialParams initialParams;

  @override
  State<FirstOpenPage> createState() => _FirstOpenPageState();
}

class _FirstOpenPageState extends State<FirstOpenPage>
    with ViewModelStateMixinAuto<FirstOpenViewState, FirstOpenViewModel, FirstOpenPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => FirstOpenLayout(
      onGetStarted: state.isLoading ? null : viewModel.register,
      onSignIn: state.isLoading ? null : viewModel.signIn,
    ),
  );
}
