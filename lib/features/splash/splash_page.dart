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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: stateObserver(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fitness_center, size: 64),
                  const SizedBox(height: 20),
                  Text(
                    state.appName,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 24),
                  if (state.isResolving)
                    const CircularProgressIndicator()
                  else if (state.canRetry)
                    FilledButton(
                      onPressed: viewModel.resolveDestination,
                      child: const Text('Повторить'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
