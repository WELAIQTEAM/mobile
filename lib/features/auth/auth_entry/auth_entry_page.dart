import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_presentation_view_state.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_view_model.dart';

class AuthEntryPage extends StatefulWidget with HasInitialParams {
  const AuthEntryPage({super.key, required this.initialParams});

  @override
  final AuthEntryInitialParams initialParams;

  @override
  State<AuthEntryPage> createState() => _AuthEntryPageState();
}

class _AuthEntryPageState extends State<AuthEntryPage>
    with ViewModelStateMixinAuto<AuthEntryViewState, AuthEntryViewModel, AuthEntryPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: stateObserver(
        builder: (context, state) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.fitness_center, color: FitColors.accent),
                  SizedBox(width: 10),
                  Text(
                    'FitAI',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: FitColors.accent20,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: FitColors.accent,
                  size: 48,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Продолжим вместе',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                'Войдите или создайте аккаунт, чтобы сохранить план и результаты тренировок.',
                style: TextStyle(
                  color: FitColors.muted,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const Spacer(),
              Text(
                'Logto client_id: ${state.logtoClientId}',
                style: const TextStyle(color: FitColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: state.isLoading ? null : viewModel.signIn,
                child: Text(state.isLoading ? 'Открываем Logto…' : 'Войти'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: state.isLoading ? null : viewModel.register,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                ),
                child: const Text('Создать аккаунт'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
