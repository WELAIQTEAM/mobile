import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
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
    with
        ViewModelStateMixinAuto<
          FirstOpenViewState,
          FirstOpenViewModel,
          FirstOpenPage
        > {
  final _pageController = PageController();

  static const _slides = [
    _FeatureSlide(
      icon: Icons.auto_awesome_outlined,
      eyebrow: 'FITAI · ПЛАН',
      title: 'Тренировка под ваши цели',
      description:
          'Соберите удобный план и возвращайтесь к нему перед каждым занятием.',
    ),
    _FeatureSlide(
      icon: Icons.fitness_center_outlined,
      eyebrow: 'FITAI · ПРОЦЕСС',
      title: 'Каждый подход на виду',
      description:
          'Следите за упражнениями, весом и повторениями прямо во время тренировки.',
    ),
    _FeatureSlide(
      icon: Icons.insights_outlined,
      eyebrow: 'FITAI · ПРОГРЕСС',
      title: 'Начните двигаться вперёд',
      description:
          'Сохраняйте результаты и замечайте, как меняется ваша сила со временем.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showStep(int step) => _pageController.animateToPage(
    step,
    duration: const Duration(milliseconds: 380),
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: stateObserver(
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  const Icon(Icons.fitness_center, color: FitColors.accent),
                  const SizedBox(width: 10),
                  const Text(
                    'FitAI',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  if (state.step < FirstOpenViewModel.stepCount - 1)
                    TextButton(
                      onPressed: () =>
                          _showStep(FirstOpenViewModel.stepCount - 1),
                      child: const Text('Пропустить'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: viewModel.onStepChanged,
                itemBuilder: (context, index) => _slides[index],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (
                        var index = 0;
                        index < FirstOpenViewModel.stepCount;
                        index++
                      )
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: state.step == index ? 28 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: state.step == index
                                ? FitColors.accent
                                : FitColors.border,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: state.isOpeningAuth
                        ? null
                        : state.step == FirstOpenViewModel.stepCount - 1
                        ? viewModel.onStartUsing
                        : () => _showStep(state.step + 1),
                    child: Text(
                      state.isOpeningAuth
                          ? 'Открываем вход…'
                          : state.step == FirstOpenViewModel.stepCount - 1
                          ? 'Начать пользоваться'
                          : 'Далее',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FeatureSlide extends StatelessWidget {
  const _FeatureSlide({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0x66B81A3D), FitColors.background],
            ),
            border: Border.all(color: const Color(0x44E06B85)),
          ),
          child: Icon(icon, size: 94, color: FitColors.accent),
        ),
        const SizedBox(height: 42),
        Text(
          eyebrow,
          style: const TextStyle(
            color: FitColors.accent,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 14),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: FitColors.muted,
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}
