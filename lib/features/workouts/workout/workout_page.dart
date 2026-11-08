import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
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
    with ViewModelStateMixinAuto<WorkoutViewState, WorkoutViewModel, WorkoutPage> {
  static const _panel = Color(0xFF101014);
  static const _card = Color(0xFF1B1B20);
  static const _control = Color(0xFF26262D);
  static const _muted = Color(0xFFA7A3AE);
  double? _dragOffset;
  double? _sheetHeight;

  void _sheetDragStart(WorkoutViewState state, double expandedHeight) {
    setState(() => _sheetHeight = state.isCollapsed ? 133 : expandedHeight);
  }

  void _sheetDragUpdate(DragUpdateDetails details, double expandedHeight) {
    setState(() => _sheetHeight = ((_sheetHeight ?? expandedHeight) - details.delta.dy).clamp(133.0, expandedHeight));
  }

  void _sheetDragEnd(DragEndDetails details, double expandedHeight) {
    final velocity = details.primaryVelocity ?? 0;
    final collapse = velocity.abs() > 200 ? velocity > 0 : (_sheetHeight ?? expandedHeight) < (133 + expandedHeight) / 2;
    setState(() => _sheetHeight = null);
    if (collapse) {
      viewModel.collapseSheet();
    } else {
      viewModel.expandSheet();
    }
  }

  void _dragStart(WorkoutViewState state, double width) {
    setState(() => _dragOffset = state.isExerciseListOpen ? width : 0);
  }

  void _dragUpdate(DragUpdateDetails details, double width) {
    setState(() => _dragOffset = ((_dragOffset ?? 0) + details.delta.dx).clamp(0.0, width));
  }

  void _dragEnd(DragEndDetails details, double width) {
    final velocity = details.primaryVelocity ?? 0;
    final open = velocity.abs() > 200 ? velocity > 0 : (_dragOffset ?? 0) >= width / 2;
    setState(() => _dragOffset = null);
    if (open) {
      viewModel.openExerciseList();
    } else {
      viewModel.closeExerciseList();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FitColors.background,
    body: stateObserver(
      builder: (context, state) {
        final resting = state.phase == WorkoutPhase.rest;
        final expandedHeight = resting ? 450.0 : 440.0;
        return LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = (constraints.maxWidth - 80).clamp(0.0, 310.0);
            final headerHeight = MediaQuery.paddingOf(context).top + 52;
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(top: headerHeight, child: _exerciseList(state, panelWidth)),
                AnimatedPositioned(
                  duration: _dragOffset == null ? const Duration(milliseconds: 260) : Duration.zero,
                  curve: Curves.easeOutCubic,
                  top: headerHeight,
                  bottom: 0,
                  left: _dragOffset ?? (state.isExerciseListOpen ? panelWidth : 0),
                  width: constraints.maxWidth,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragStart: (_) => _dragStart(state, panelWidth),
                    onHorizontalDragUpdate: (details) => _dragUpdate(details, panelWidth),
                    onHorizontalDragEnd: (details) => _dragEnd(details, panelWidth),
                    onHorizontalDragCancel: () => setState(() => _dragOffset = null),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const Positioned.fill(
                          child: ColoredBox(color: FitColors.background),
                        ),
                        Positioned.fill(
                          bottom: 90,
                          child: ExerciseVideo(
                            videoUrl: state.exerciseVideoUrl,
                            imageUrl: state.exerciseImageUrl,
                            autoplay: true,
                            isPlaying: !resting,
                            background: true,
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
                          top: 12,
                          left: 24,
                          right: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                  color: const Color(0x660C0C10),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.videocam_outlined, size: 14),
                                    SizedBox(width: 6),
                                    Text('Техника упражнения', style: TextStyle(fontSize: 11)),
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
                          child: GestureDetector(
                            onVerticalDragStart: (_) => _sheetDragStart(state, expandedHeight),
                            onVerticalDragUpdate: (details) => _sheetDragUpdate(details, expandedHeight),
                            onVerticalDragEnd: (details) => _sheetDragEnd(details, expandedHeight),
                            onVerticalDragCancel: () => setState(() => _sheetHeight = null),
                            child: AnimatedContainer(
                            duration: _sheetHeight == null ? const Duration(milliseconds: 260) : Duration.zero,
                            curve: Curves.easeOutCubic,
                            height: _sheetHeight ?? (state.isCollapsed ? 133 : expandedHeight),
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: _panel,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                              border: Border(top: BorderSide(color: Color(0xFF2C2C32))),
                            ),
                            child: ClipRect(
                              child: OverflowBox(
                                alignment: Alignment.topCenter,
                                minHeight: expandedHeight,
                                maxHeight: expandedHeight,
                                child: SafeArea(
                              top: false,
                              child: Column(
                                children: [
                                  GestureDetector(
                                    onTap: state.isCollapsed ? viewModel.expandSheet : viewModel.collapseSheet,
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
                                      child: IgnorePointer(
                                        ignoring: state.isBusy,
                                        child: state.isCollapsed && _sheetHeight == null
                                            ? _collapsedPanel(state)
                                            : resting
                                            ? _restPanel(state)
                                            : _setPanel(state),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                                ),
                              ),
                            ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: headerHeight,
                  child: _header(state),
                ),
              ],
            );
          },
        );
      },
    ),
  );

  Widget _header(WorkoutViewState state) {
    final startedAt = state.workout?.startedAt;
    final elapsed = startedAt == null ? null : DateTime.now().difference(startedAt).inSeconds.clamp(0, 9999999);
    return Container(
      color: const Color(0xEE0C0C10),
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, left: 20, right: 20),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: viewModel.navigateBack,
              child: Row(
                children: [
                  const Icon(Icons.chevron_left, size: 22),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      state.workoutTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (state.isBusy)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Тренировка', style: TextStyle(fontSize: 10, color: Color(0xFFC4C0C9))),
              Row(
                children: [
                  const Icon(Icons.circle, size: 5, color: Color(0xFF83D8B1)),
                  const SizedBox(width: 9),
                  Text(
                    elapsed == null ? '—' : _time(elapsed),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _exerciseList(WorkoutViewState state, double width) {
    final executions = state.workout?.executions ?? [];
    final items = state.exercises;
    int completedSets(int index) {
      final planned = items[index].planned;
      final ids = planned.workingSets.map((set) => set.id).toSet();
      return executions
          .where((e) => e.plannedExerciseId == planned.id)
          .expand((e) => e.sets)
          .where((set) => set.outcome == WorkoutSetOutcome.performed && ids.contains(set.plannedSetId))
          .map((set) => set.plannedSetId)
          .toSet()
          .length;
    }

    final completed = List.generate(items.length, completedSets);
    final completedExercises = List.generate(
      items.length,
      (i) => items[i].planned.workingSets.isNotEmpty && completed[i] >= items[i].planned.workingSets.length,
    ).where((value) => value).length;
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => _dragStart(state, width),
        onHorizontalDragUpdate: (details) => _dragUpdate(details, width),
        onHorizontalDragEnd: (details) => _dragEnd(details, width),
        onHorizontalDragCancel: () => setState(() => _dragOffset = null),
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text('Упражнения', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
                child: Text(
                  '$completedExercises из ${items.length} выполнено',
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final total = items[index].planned.workingSets.length;
                    final done = completed[index];
                    final exerciseExecutions = executions.where((e) => e.plannedExerciseId == items[index].planned.id);
                    final skipped = exerciseExecutions.any((e) => e.outcome == 'skipped');
                    final recordedIds = exerciseExecutions.expand((e) => e.sets).map((set) => set.plannedSetId).toSet();
                    final hasPending = items[index].planned.workingSets.any((set) => !recordedIds.contains(set.id));
                    final isDone = total > 0 && done >= total;
                    final current = index == state.exerciseIndex && !isDone && !skipped;
                    final statusColor = isDone
                        ? const Color(0xFF83D8B1)
                        : current
                        ? const Color(0xFFFF91A9)
                        : _muted;
                    return GestureDetector(
                      onTap: !state.isBusy && (current || (!skipped && hasPending))
                          ? () => viewModel.selectExercise(index)
                          : null,
                      child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: current ? const Color(0xFF2B1720) : _card,
                        borderRadius: BorderRadius.circular(16),
                        border: current ? Border.all(color: FitColors.primary) : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? const Color(0xFF213A30)
                                      : current
                                      ? FitColors.primary
                                      : const Color(0xFF2B2B32),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  isDone ? '✓' : '${index + 1}',
                                  style: TextStyle(
                                    color: isDone ? statusColor : Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      items[index].exercise.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      skipped
                                          ? 'Пропущено'
                                          : isDone
                                          ? 'Выполнено'
                                          : current
                                          ? 'Сейчас · подход ${state.setNumber} из $total'
                                          : 'Далее',
                                      style: TextStyle(fontSize: 11, color: statusColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          Text('$done / $total подхода', style: const TextStyle(fontSize: 11, color: _muted)),
                          const SizedBox(height: 9),
                          Row(
                            children: List.generate(
                              total,
                              (setIndex) => Expanded(
                                child: Container(
                                  height: 4,
                                  margin: EdgeInsets.only(right: setIndex == total - 1 ? 0 : 6),
                                  decoration: BoxDecoration(
                                    color: setIndex < done
                                        ? const Color(0xFF83D8B1)
                                        : current && setIndex == state.setNumber - 1
                                        ? FitColors.primary
                                        : const Color(0xFF36363E),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      ),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 12, 12, 32),
                child: Center(
                  child: Text('Свайп влево — к упражнению', style: TextStyle(fontSize: 11, color: _muted)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
      _panelHeading(state.showsRecordedSet ? 'Отдых после подхода ${state.setNumber}' : 'Отдых'),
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
      if (state.showsRecordedSet) Container(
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
        !state.showsRecordedSet
            ? 'Далее · Подход ${state.setNumber} из ${state.totalSets}'
            : state.isLastSet ? 'Упражнение завершено' : 'Следующий · Подход ${state.setNumber + 1} из ${state.totalSets}',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 5),
      if (!state.showsRecordedSet || !state.isLastSet)
        Text(
          '${state.weightKg} кг × ${state.repetitions} · Автостарт после отдыха',
          style: const TextStyle(color: _muted, fontSize: 12),
        ),
      const Spacer(),
      _primaryButton(
        state.showsRecordedSet && state.isLastSet ? 'Продолжить' : 'Начать раньше',
        viewModel.startNextSet,
      ),
      const SizedBox(height: 10),
      _secondaryButton('Завершить упражнение', viewModel.finishExercise),
      const SizedBox(height: 15),
    ],
  );

  Widget _panelHeading(String title) => SizedBox(
    height: 28,
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    ),
  );

  Widget _numberControl(String label, int value, void Function(int) onChange) => Container(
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

  Widget _textAction(String label, VoidCallback onTap, {bool muted = false}) => GestureDetector(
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
