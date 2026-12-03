import 'dart:async';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/splash/splash_layout.dart';
import 'package:fitai/features/splash/splash_presentation_view_state.dart';
import 'package:flutter/material.dart';

import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';
import 'package:fitai/features/splash/splash_view_model.dart';

class SplashPage extends StatefulWidget with HasInitialParams {
  const SplashPage({super.key, required this.initialParams});

  @override
  final SplashInitialParams initialParams;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with ViewModelStateMixinAuto<SplashViewState, SplashViewModel, SplashPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(precacheImage(Assets.home.coach.provider(), context));
  }

  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => SplashLayout(
      onAnimationFinished: viewModel.onAnimationFinished,
      onRetry: state.canRetry ? viewModel.resolveDestination : null,
    ),
  );
}
