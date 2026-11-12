import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_segmented_progress.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';

class WorkoutPage extends StatefulWidget with HasInitialParams {
  const WorkoutPage({super.key, required this.initialParams});

  @override
  final WorkoutInitialParams initialParams;

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage>
    with ViewModelStateMixinAuto<WorkoutViewState, WorkoutViewModel, WorkoutPage> {
  double? _sheetHeight;

  String _time(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  double _exerciseProgress(WorkoutViewState state, int index) {
    final exercise = state.exercises[index].planned;
    final sets = exercise.workingSets;
    if (sets.isEmpty) return 0;
    final plannedIds = sets.map((set) => set.id).toSet();
    final performedIds = <String>{};
    for (final execution in state.workout?.executions ?? []) {
      for (final set in execution.sets) {
        final id = set.plannedSetId;
        if (id != null && plannedIds.contains(id) && set.outcome == WorkoutSetOutcome.performed) {
          performedIds.add(id);
        }
      }
    }
    if (index == state.exerciseIndex && state.showsRecordedSet && state.setNumber <= sets.length) {
      performedIds.add(sets[state.setNumber - 1].id);
    }
    return performedIds.length / sets.length;
  }

  WorkoutSetExecution? _recorded(WorkoutViewState state, int index) {
    if (state.exercises.isEmpty) return null;
    final exercise = state.exercises[state.exerciseIndex].planned;
    final sets = exercise.workingSets;
    if (index >= sets.length) return null;
    for (final execution in (state.workout?.executions ?? []).reversed) {
      if (execution.plannedExerciseId != exercise.id) continue;
      for (final set in execution.sets.reversed) {
        if (set.plannedSetId == sets[index].id) return set;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    backgroundColor: UiKitTheme.of(context).surface,
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: stateObserver(
        builder: (context, state) => _WorkoutExitMenu(
          enabled: !state.isBusy,
          onOpened: viewModel.openExitMenu,
          onCanceled: viewModel.dismissExitMenu,
          onFinish: viewModel.finishFromMenu,
          onDetails: viewModel.returnToWorkoutDetails,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: UiKitButton(
            label: 'Все упражнения',
            onPressed: viewModel.openExerciseList,
            size: UiKitButtonSize.compact,
            width: UiKitButtonWidth.content,
            variant: UiKitButtonVariant.secondary,
          ),
        ),
      ],
    ),
    body: stateObserver(
      builder: (context, state) {
        final theme = UiKitTheme.of(context);
        final resting = state.phase == WorkoutPhase.rest;
        return LayoutBuilder(
          builder: (context, constraints) {
            final expanded = constraints.maxHeight * .5;
            final collapsed = 184.0.clamp(0.0, expanded);
            return Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity.abs() < 200) return;
                    viewModel.selectExercise(state.exerciseIndex + (velocity < 0 ? 1 : -1));
                  },
                  child: ExerciseVideo(
                    videoUrl: state.exerciseVideoUrl,
                    imageUrl: state.exerciseImageUrl,
                    autoplay: true,
                    isPlaying: !resting,
                    background: true,
                  ),
                ),
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xBB0C0C10), Color(0x000C0C10), Color(0x660C0C10)],
                        stops: [0, .45, 1],
                      ),
                    ),
                  ),
                ),
                if (resting || state.canRetryFinish)
                  Positioned.fill(
                    bottom: collapsed,
                    child: ColoredBox(
                      color: const Color(0xB50C0C10),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (state.canRetryFinish)
                              Text('Не удалось завершить тренировку', style: theme.text.s16.w400.primary)
                            else ...[
                              Text('Следующий подход через:', style: theme.text.s16.w400.primary),
                              const SizedBox(height: 12),
                              Text(_time(state.seconds), style: theme.text.s48.w700.primary),
                            ],
                            TextButton(
                              onPressed: state.isBusy
                                  ? null
                                  : state.canRetryFinish
                                  ? viewModel.retryFinish
                                  : viewModel.startNextSet,
                              child: Text(state.canRetryFinish ? 'Повторить завершение' : 'Продолжить'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: MediaQuery.viewPaddingOf(context).top + kToolbarHeight + 15,
                  left: 19,
                  right: 19,
                  child: _WorkoutProgress(state: state, exerciseProgress: _exerciseProgress),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    onVerticalDragStart: (_) => setState(() => _sheetHeight = state.isCollapsed ? collapsed : expanded),
                    onVerticalDragUpdate: (details) => setState(
                      () => _sheetHeight = ((_sheetHeight ?? collapsed) - details.delta.dy).clamp(collapsed, expanded),
                    ),
                    onVerticalDragEnd: (details) {
                      final open = (details.primaryVelocity ?? 0).abs() > 200
                          ? (details.primaryVelocity ?? 0) < 0
                          : (_sheetHeight ?? collapsed) > (collapsed + expanded) / 2;
                      setState(() => _sheetHeight = null);
                      if (open) {
                        viewModel.expandSheet();
                      } else {
                        viewModel.collapseSheet();
                      }
                    },
                    child: AnimatedContainer(
                      duration: _sheetHeight == null ? const Duration(milliseconds: 220) : Duration.zero,
                      constraints: BoxConstraints(
                        minHeight: state.isCollapsed && _sheetHeight == null ? collapsed : 0,
                        maxHeight: _sheetHeight ?? (state.isCollapsed ? collapsed : expanded),
                      ),
                      decoration: BoxDecoration(color: theme.surface),
                      child: ClipRect(child: _journal(state)),
                    ),
                  ),
                ),
                IgnorePointer(
                  ignoring: !state.isExerciseListOpen,
                  child: AnimatedOpacity(
                    opacity: state.isExerciseListOpen ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: GestureDetector(
                      onTap: viewModel.closeExerciseList,
                      child: const ColoredBox(color: Colors.black54),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: IgnorePointer(
                    ignoring: !state.isExerciseListOpen,
                    child: AnimatedSlide(
                      offset: state.isExerciseListOpen ? Offset.zero : const Offset(0, 1),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: GestureDetector(
                        onVerticalDragEnd: (details) {
                          if ((details.primaryVelocity ?? 0) > 200) viewModel.closeExerciseList();
                        },
                        child: SizedBox(
                          height: constraints.maxHeight * .9,
                          child: Material(
                            color: theme.surface,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                            clipBehavior: Clip.antiAlias,
                            child: _exerciseList(state),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );

  Widget _handle() => Center(
    child: Container(
      margin: const EdgeInsets.fromLTRB(0, 8, 0, 26),
      width: 28,
      height: 2,
      decoration: BoxDecoration(color: UiKitTheme.of(context).textSecondary, borderRadius: BorderRadius.circular(4)),
    ),
  );

  Widget _journal(WorkoutViewState state) {
    final theme = UiKitTheme.of(context);
    final exercise = state.exercises.isEmpty ? null : state.exercises[state.exerciseIndex];
    final sets = exercise?.planned.workingSets ?? [];
    return SingleChildScrollView(
      physics: state.isCollapsed ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: state.isCollapsed ? viewModel.expandSheet : viewModel.collapseSheet,
            child: _handle(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.exerciseName, style: theme.text.s24.w700.primary),
                const SizedBox(height: 4),
                Text(
                  '${state.totalSets} подхода · ${state.targetMinReps}–${state.targetMaxReps} повторений',
                  style: theme.text.s16.w400.secondary,
                ),
                const SizedBox(height: 20),
                Text('Журнал выполнения', style: theme.text.s16.w700.primary),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 289),
                  child: Row(
                    children: [
                      Expanded(flex: 75, child: Text('Подход', style: theme.text.s12.w400.secondary)),
                      Expanded(flex: 94, child: Text('Повтор', style: theme.text.s12.w400.secondary)),
                      Expanded(flex: 88, child: Text('Вес', style: theme.text.s12.w400.secondary)),
                      const SizedBox(width: 32),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < (sets.isEmpty ? state.totalSets : sets.length); i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _setRow(state, i),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _setRow(WorkoutViewState state, int index) {
    final recorded = _recorded(state, index);
    final done =
        recorded?.outcome == WorkoutSetOutcome.performed || (state.showsRecordedSet && index == state.setNumber - 1);
    final active = index == state.setNumber - 1 && !done && state.phase == WorkoutPhase.set;
    final sets = state.exercises.isEmpty ? null : state.exercises[state.exerciseIndex].planned.workingSets;
    final planned = sets != null && index < sets.length ? sets[index] : null;
    return UiKitSetRow(
      key: ValueKey('${state.exerciseIndex}:$index'),
      number: index + 1,
      repetitions: active ? state.repetitions : recorded?.repetitions ?? planned?.minReps ?? 0,
      weight: active ? state.weightKg : recorded?.weightKg?.round() ?? planned?.targetWeightKg?.round() ?? 0,
      isActive: active,
      isDone: done,
      isBusy: state.isBusy,
      onRepetitionsChanged: viewModel.setRepetitions,
      onWeightChanged: viewModel.setWeight,
      onComplete: () {
        FocusScope.of(context).unfocus();
        viewModel.logSet();
      },
    );
  }

  Widget _exerciseList(WorkoutViewState state) {
    final theme = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(behavior: HitTestBehavior.opaque, onTap: viewModel.closeExerciseList, child: _handle()),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Text('Все упражнения', style: theme.text.s20.w700.primary),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: state.exercises.length,
            itemBuilder: (context, index) {
              final item = state.exercises[index];
              final current = index == state.exerciseIndex;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: FitImage(url: item.exercise.imageUrl, width: 48, height: 48),
                ),
                title: Text(item.exercise.name, style: theme.text.s16.w600.primary),
                subtitle: Text('${item.planned.workingSets.length} подходов${current ? ' · сейчас' : ''}'),
                trailing: current ? Icon(Icons.play_arrow, color: theme.accent) : null,
                onTap: state.isBusy ? null : () => viewModel.selectExercise(index),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WorkoutExitMenu extends StatefulWidget {
  const _WorkoutExitMenu({
    required this.enabled,
    required this.onOpened,
    required this.onCanceled,
    required this.onFinish,
    required this.onDetails,
  });

  final bool enabled;
  final VoidCallback onOpened;
  final VoidCallback onCanceled;
  final VoidCallback onFinish;
  final VoidCallback onDetails;

  @override
  State<_WorkoutExitMenu> createState() => _WorkoutExitMenuState();
}

class _WorkoutExitMenuState extends State<_WorkoutExitMenu> with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  late final _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
  bool _closing = false;

  void _open() {
    if (!widget.enabled || _portal.isShowing) return;
    widget.onOpened();
    setState(_portal.show);
    _animation.forward(from: 0);
  }

  Future<void> _close({VoidCallback? action}) async {
    if (_closing || !_portal.isShowing) return;
    _closing = true;
    await _animation.reverse();
    if (!mounted) return;
    setState(_portal.hide);
    _closing = false;
    if (action == null) {
      widget.onCanceled();
    } else {
      action();
    }
  }

  @override
  void dispose() {
    if (_portal.isShowing) widget.onCanceled();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return PopScope(
      canPop: !_portal.isShowing,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _portal.isShowing) _close();
      },
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (context) => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _close(),
              ),
            ),
            Positioned.fill(
              child: CompositedTransformFollower(
                link: _link,
                showWhenUnlinked: false,
                targetAnchor: Alignment.bottomLeft,
                followerAnchor: Alignment.topLeft,
                offset: const Offset(8, 4),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      final value = Curves.easeOutCubic.transform(_animation.value);
                      return Opacity(
                        opacity: value,
                        child: Transform.scale(
                          scale: 0.94 + value * 0.06,
                          alignment: Alignment.topLeft,
                          child: child,
                        ),
                      );
                    },
                    child: SizedBox(
                      width: (MediaQuery.sizeOf(context).width - 24).clamp(0.0, 300.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: theme.surface.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: theme.textSecondary.withValues(alpha: 0.35)),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _WorkoutMenuItem(
                                      icon: Icons.check_circle_outline,
                                      label: 'Завершить тренировку',
                                      onTap: () => _close(action: widget.onFinish),
                                    ),
                                    Divider(height: 1, thickness: 1, color: theme.overlayBright),
                                    _WorkoutMenuItem(
                                      icon: Icons.arrow_back,
                                      label: 'Вернуться к деталям тренировки',
                                      onTap: () => _close(action: widget.onDetails),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: CompositedTransformTarget(
          link: _link,
          child: IconButton(
            onPressed: widget.enabled ? _open : null,
            tooltip: 'Действия с тренировкой',
            icon: const Icon(Icons.close),
          ),
        ),
      ),
    );
  }
}

class _WorkoutMenuItem extends StatelessWidget {
  const _WorkoutMenuItem({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 24, color: theme.textPrimary),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: theme.text.s16.w400.primary)),
          ],
        ),
      ),
    );
  }
}

class _WorkoutProgress extends StatelessWidget {
  const _WorkoutProgress({required this.state, required this.exerciseProgress});

  final WorkoutViewState state;
  final double Function(WorkoutViewState state, int index) exerciseProgress;

  @override
  Widget build(BuildContext context) {
    final counts = [for (final item in state.exercises) item.planned.workingSets.length];
    final total = counts.fold<int>(0, (sum, count) => sum + count);
    final completed = <double>[
      for (var index = 0; index < counts.length; index++) exerciseProgress(state, index),
    ];
    final percent = total == 0
        ? 0
        : (List.generate(
                    counts.length,
                    (index) => counts[index] * completed[index],
                  ).fold<double>(0, (sum, value) => sum + value) *
                  100 /
                  total)
              .round();
    final startedAt = state.workout?.startedAt;
    final seconds = startedAt == null
        ? state.seconds
        : DateTime.now().difference(startedAt).inSeconds.clamp(0, 9999999);
    final time = '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    return UiKitSegmentedProgress(
      timeLabel: time,
      totalPercent: percent,
      segments: [for (final progress in completed) UiKitProgressSegment(percent: progress * 100)],
    );
  }
}
