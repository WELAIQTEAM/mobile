import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_presentation_view_state.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_view_model.dart';

class OnboardingPage extends StatefulWidget with HasInitialParams {
  const OnboardingPage({super.key, required this.initialParams});

  @override
  final OnboardingInitialParams initialParams;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with ViewModelStateMixinAuto<OnboardingViewState, OnboardingViewModel, OnboardingPage> {
  final _pager = PageController();
  final _weight = TextEditingController();
  final _pushUps = TextEditingController();
  final _bench = TextEditingController();
  final _squat = TextEditingController();

  @override
  void initState() {
    super.initState();
    final answers = viewModel.state.answers;
    _weight.text = '${answers.weightKg}';
    _pushUps.text = answers.pushUps?.toString() ?? '';
    _bench.text = answers.benchPressKg?.toString() ?? '';
    _squat.text = answers.squatKg?.toString() ?? '';
  }

  @override
  void dispose() {
    _pager.dispose();
    _weight.dispose();
    _pushUps.dispose();
    _bench.dispose();
    _squat.dispose();
    super.dispose();
  }

  void _toStep(int step) {
    if (step == 0) {
      viewModel.onBack();
    } else {
      viewModel.onNext();
    }
    _pager.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => UiKitScaffold(
      backgroundColor: FitColors.background,
      bottomActions: UiKitBottomActions(
        color: FitColors.background,
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: state.isSaving
                  ? null
                  : state.step == 0
                  ? () => _toStep(1)
                  : viewModel.onFinish,
              child: Text(
                state.isSaving
                    ? 'Сохраняем…'
                    : state.step == 0
                    ? 'Продолжить'
                    : 'Готово, к тренировкам',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Данные можно изменить в профиле',
              style: TextStyle(fontSize: 12, color: FitColors.muted),
            ),
          ],
        ),
      ),
      bodyBuilder: (context, insets) => Padding(
        padding: EdgeInsets.only(top: insets.top, left: insets.left, right: insets.right),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 12),
              child: Row(
                children: [
                  if (state.step == 1)
                    IconButton(
                      onPressed: () => _toStep(0),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  Expanded(
                    child: Row(
                      children: List.generate(
                        2,
                        (index) => Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: index <= state.step ? FitColors.primary : FitColors.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Шаг ${state.step + 1} из 2',
                    style: const TextStyle(color: FitColors.accent),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pager,
                onPageChanged: (index) => index == 0 ? viewModel.onBack() : viewModel.onNext(),
                children: [_about(state, insets.bottom), _strength(state, insets.bottom)],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _about(OnboardingViewState state, double bottomInset) => ListView(
    padding: EdgeInsets.only(left: 20, top: 16, right: 20, bottom: bottomInset + 20),
    children: [
      Text('Немного о себе', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text(
        'Это поможет подобрать комфортную нагрузку для первых тренировок.',
        style: TextStyle(fontSize: 15, color: FitColors.muted),
      ),
      const SizedBox(height: 24),
      const Text('Пол', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(child: _gender('male', 'Мужской', state)),
          const SizedBox(width: 10),
          Expanded(child: _gender('female', 'Женский', state)),
        ],
      ),
      const SizedBox(height: 8),
      const Text(
        'Используем только для расчёта нагрузки',
        style: TextStyle(fontSize: 12, color: FitColors.muted),
      ),
      const SizedBox(height: 24),
      const Text('Ваш вес', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      _numberField(_weight, 'кг', viewModel.setWeight, hint: '78'),
    ],
  );

  Widget _gender(String value, String label, OnboardingViewState state) {
    final selected = state.answers.gender == value;
    return Material(
      color: selected ? FitColors.accent20 : FitColors.surfaceSoft,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: selected ? FitColors.accent : FitColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => viewModel.selectGender(value),
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  size: 20,
                  color: selected ? FitColors.accent : FitColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _strength(OnboardingViewState state, double bottomInset) => ListView(
    padding: EdgeInsets.only(left: 20, top: 16, right: 20, bottom: bottomInset + 20),
    children: [
      Text('С чего начнём?', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text(
        'Укажите примерные результаты. Это ориентир, а не проверка силы.',
        style: TextStyle(fontSize: 15, color: FitColors.muted),
      ),
      const SizedBox(height: 24),
      _strengthField(
        'Максимум отжиманий',
        'pushUps',
        _pushUps,
        state.answers.pushUps,
        'повторов',
        'За один подход, с хорошей техникой',
        '20',
      ),
      const SizedBox(height: 18),
      _strengthField(
        'Жим штанги лёжа',
        'benchPress',
        _bench,
        state.answers.benchPressKg,
        'кг',
        'Рабочий вес на 8 повторов, включая гриф',
        '60',
      ),
      const SizedBox(height: 18),
      _strengthField(
        'Присед со штангой',
        'squat',
        _squat,
        state.answers.squatKg,
        'кг',
        'Рабочий вес на 8 повторов, включая гриф',
        '80',
      ),
      const SizedBox(height: 24),
      const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: FitColors.accent),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Если выберете «Не знаю», начнём с лёгкого веса и уточним его на тренировке.',
              style: TextStyle(color: FitColors.muted, fontSize: 13),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _strengthField(
    String label,
    String field,
    TextEditingController controller,
    int? value,
    String unit,
    String help,
    String hint,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.clear();
              viewModel.setUnknown(field);
            },
            child: Text(
              'Не знаю',
              style: TextStyle(
                color: value == null ? FitColors.accent : FitColors.muted,
              ),
            ),
          ),
        ],
      ),
      _numberField(
        controller,
        unit,
        (text) => viewModel.setStrength(field, text),
        hint: hint,
      ),
      const SizedBox(height: 6),
      Text(help, style: const TextStyle(fontSize: 12, color: FitColors.muted)),
    ],
  );

  Widget _numberField(
    TextEditingController controller,
    String unit,
    ValueChanged<String> changed, {
    required String hint,
  }) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    onChanged: changed,
    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
    decoration: InputDecoration(
      hintText: hint,
      suffixText: unit,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
    ),
  );
}
