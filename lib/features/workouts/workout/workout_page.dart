import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';

class WorkoutPage extends StatefulWidget with HasInitialParams {
  const WorkoutPage({super.key, required this.initialParams});

  @override
  final WorkoutInitialParams initialParams;

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage>
    with
        ViewModelStateMixinAuto<
          WorkoutViewState,
          WorkoutViewModel,
          WorkoutPage
        > {
  static const _panel = Color(0xFF101014);
  static const _card = Color(0xFF1B1B20);
  static const _control = Color(0xFF26262D);
  static const _muted = Color(0xFFA7A3AE);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FitColors.background,
    body: stateObserver(
      builder: (context, state) {
        final resting = state.phase == WorkoutPhase.rest;
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              bottom: 90,
              child: Image.asset(
                'assets/workout/bench_press.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xC90C0C10),
                      Color(0x7A0C0C10),
                      Color(0x000C0C10),
                      Color(0x990C0C10),
                      FitColors.background,
                    ],
                    stops: [0, .22, .43, .73, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 10,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: viewModel.navigateBack,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.chevron_left, size: 18),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    state.workoutTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Подход ${state.setNumber} из ${state.totalSets}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFC4C0C9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    state.exerciseName,
                    style: const TextStyle(
                      fontSize: 29,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 38),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x660C0C10),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam_outlined, size: 14),
                        SizedBox(width: 6),
                        Text(
                          'Техника упражнения',
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (resting)
              Positioned(
                bottom: 471,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151519),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Ⅱ  На паузе',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                height: state.isCollapsed
                    ? 133
                    : resting
                    ? 450
                    : 440,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: _panel,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(top: BorderSide(color: Color(0xFF2C2C32))),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: state.isCollapsed
                            ? viewModel.expandSheet
                            : viewModel.collapseSheet,
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          height: 27,
                          width: double.infinity,
                          child: Center(
                            child: Container(
                              height: 4,
                              width: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF414148),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(21, 0, 21, 0),
                          child: state.isCollapsed
                              ? _collapsedPanel(state)
                              : resting
                              ? _restPanel(state)
                              : _setPanel(state),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _collapsedPanel(WorkoutViewState state) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.phase == WorkoutPhase.rest ? 'Время отдыха' : 'Время подхода',
            style: const TextStyle(fontSize: 11, color: _muted),
          ),
          const SizedBox(height: 2),
          Text(
            _time(state.seconds),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ],
      ),
      const Spacer(),
      OutlinedButton.icon(
        onPressed: viewModel.expandSheet,
        icon: const Icon(Icons.keyboard_arrow_up, size: 18),
        label: const Text('Раскрыть'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFEA7894),
          backgroundColor: const Color(0xFF32151F),
          side: const BorderSide(color: Color(0xFF6D2439)),
          minimumSize: const Size(122, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    ],
  );

  Widget _setPanel(WorkoutViewState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _panelHeading('Подход ${state.setNumber} из ${state.totalSets}'),
      const SizedBox(height: 3),
      Text(
        _time(state.seconds),
        style: const TextStyle(
          fontSize: 46,
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        'Цель: ${state.targetWeightKg} кг × ${state.targetMinReps}–${state.targetMaxReps}',
        style: const TextStyle(color: _muted, fontSize: 13),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          Expanded(
            child: _numberControl(
              'Вес, кг',
              state.weightKg,
              viewModel.changeWeight,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _numberControl(
              'Повторения',
              state.repetitions,
              viewModel.changeRepetitions,
            ),
          ),
        ],
      ),
      const Spacer(),
      _primaryButton('Log set', viewModel.logSet),
      const SizedBox(height: 10),
      _secondaryButton('Завершить упражнение', viewModel.finishExercise),
      const SizedBox(height: 15),
    ],
  );

  Widget _restPanel(WorkoutViewState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _panelHeading('Отдых после подхода ${state.setNumber}'),
      const SizedBox(height: 2),
      Row(
        children: [
          Text(
            _time(state.seconds),
            style: const TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: viewModel.addRestTime,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: _control,
              minimumSize: const Size(86, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('+30 с'),
          ),
        ],
      ),
      const SizedBox(height: 5),
      Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '✓ Подход ${state.setNumber} записан',
                    style: const TextStyle(
                      color: Color(0xFFEA7894),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${state.weightKg} кг × ${state.repetitions} повторений',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _textAction('Изменить', viewModel.editLoggedSet),
                _textAction('Отменить', viewModel.undoLoggedSet, muted: true),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text(
        state.isLastSet
            ? 'Упражнение завершено'
            : 'Следующий · Подход ${state.setNumber + 1} из ${state.totalSets}',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 5),
      if (!state.isLastSet)
        Text(
          '${state.weightKg} кг × ${state.repetitions} · Автостарт после отдыха',
          style: const TextStyle(color: _muted, fontSize: 12),
        ),
      const Spacer(),
      _primaryButton(
        state.isLastSet ? 'Продолжить' : 'Начать раньше',
        viewModel.startNextSet,
      ),
      const SizedBox(height: 10),
      _secondaryButton('Завершить упражнение', viewModel.finishExercise),
      const SizedBox(height: 15),
    ],
  );

  Widget _panelHeading(String title) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      TextButton(
        onPressed: viewModel.collapseSheet,
        style: TextButton.styleFrom(
          foregroundColor: _muted,
          padding: EdgeInsets.zero,
          minimumSize: const Size(75, 28),
        ),
        child: const Text('Свернуть ⌄', style: TextStyle(fontSize: 11)),
      ),
    ],
  );

  Widget _numberControl(String label, int value, void Function(int) onChange) =>
      Container(
        height: 110,
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF29292F)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: _muted)),
            const SizedBox(height: 13),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stepButton('−', () => onChange(-1)),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _stepButton('+', () => onChange(1)),
              ],
            ),
          ],
        ),
      );

  Widget _stepButton(String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      width: 40,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _control,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _textAction(String label, VoidCallback onTap, {bool muted = false}) =>
      GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            label,
            style: TextStyle(
              fontSize: muted ? 11 : 12,
              color: muted ? _muted : Colors.white,
            ),
          ),
        ),
      );

  Widget _primaryButton(String label, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    height: 54,
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: FitColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _secondaryButton(String label, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    height: 44,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: _card,
        side: const BorderSide(color: Color(0xFF36363D)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );

  String _time(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}
