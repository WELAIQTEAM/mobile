import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/features/workouts/workout_list/workout_list_view.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_segmented_progress.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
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
  bool _showList = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) getIt<ExerciseVideoWarmup>().clear();
    });
  }

  String _time(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')} : ${(seconds % 60).toString().padLeft(2, '0')}';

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
  Widget build(BuildContext context) {
    if (_showList) {
      return Scaffold(
        backgroundColor: UiKitTheme.of(context).background,
        appBar: UiKitAppBar(
          backgroundColor: UiKitTheme.of(context).background,
          onBack: viewModel.returnToWorkoutDetails,
          backLabel: 'Вернуться к деталям тренировки',
          actions: [
            stateObserver(builder: (context, state) => UiKitButton(
              label: 'Завершить',
              onPressed: state.isBusy ? null : viewModel.finishFromMenu,
              size: UiKitButtonSize.compact,
              width: UiKitButtonWidth.content,
            )),
          ],
        ),
        body: stateObserver(builder: (context, state) => WorkoutListView(
          state: state,
          viewModel: viewModel,
          onOpenExercise: (index) async {
            await viewModel.selectExercise(index);
            if (mounted) setState(() => _showList = false);
          },
        )),
      );
    }
    return Scaffold(
    resizeToAvoidBottomInset: true,
    backgroundColor: UiKitTheme.of(context).surface,
    extendBodyBehindAppBar: true,
    appBar: UiKitAppBar(
      onBack: () => setState(() => _showList = true),
      backLabel: 'Вернуться к списку упражнений',
      actions: [
        stateObserver(builder: (context, state) => UiKitButton(
          label: 'Завершить',
          onPressed: state.isBusy ? null : viewModel.finishFromMenu,
          size: UiKitButtonSize.compact,
          width: UiKitButtonWidth.content,
        )),
        const SizedBox(width: 12),
        SizedBox.square(
          dimension: 32,
          child: stateObserver(
            builder: (context, state) => _WorkoutExitMenu(
              enabled: !state.isBusy,
              onOpened: viewModel.openExitMenu,
              onCanceled: viewModel.dismissExitMenu,
              onFinish: viewModel.finishFromMenu,
              onDetails: viewModel.returnToWorkoutDetails,
            ),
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
            final expanded = 380.0.clamp(0.0, constraints.maxHeight);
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
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      for (var index = state.exerciseIndex - 1; index <= state.exerciseIndex + 1; index++)
                        if (index >= 0 && index < state.exercises.length)
                          Positioned.fill(
                            key: ValueKey(index),
                            child: Offstage(
                              offstage: index != state.exerciseIndex,
                              child: ExerciseVideo(
                                videoUrl: state.exercises[index].exercise.videoUrl,
                                autoplay: true,
                                isActive: index == state.exerciseIndex,
                                isPlaying: index == state.exerciseIndex && !resting,
                                background: true,
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          theme.background.withValues(alpha: 0.73),
                          theme.background.withValues(alpha: 0),
                          theme.background.withValues(alpha: 0.4),
                        ],
                        stops: const [0, .45, 1],
                      ),
                    ),
                  ),
                ),
                if (resting || state.canRetryFinish)
                  Positioned.fill(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: const ColoredBox(color: UiKitColors.warmBlack88),
                      ),
                    ),
                  ),
                if (resting || state.canRetryFinish)
                  Positioned.fill(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (state.canRetryFinish)
                            Text('Не удалось завершить тренировку', style: theme.text.s16.w400.primary)
                          else ...[
                            Text(
                              'The next rep in:',
                              style: theme.text.s20.w400.primary.copyWith(fontWeight: FontWeight.w300),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: 210,
                              height: 120,
                              child: CustomPaint(
                                painter: _RestProgressPainter(state.seconds / state.restDuration),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Text(
                                    _time(state.seconds),
                                    style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 32,
                                      height: 1.25,
                                      fontWeight: FontWeight.w700,
                                      color: UiKitColors.orange300,
                                    ),
                                  ),
                                ),
                              ),
                            ),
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
                Positioned(
                  top: MediaQuery.viewPaddingOf(context).top + kToolbarHeight + 15,
                  left: 19,
                  right: 19,
                  child: _WorkoutProgress(state: state, exerciseProgress: _exerciseProgress),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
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
                        child: UiKitBottomSheetSurface(child: _journal(state)),
                      ),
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

  }

  Widget _handle() => const UiKitBottomSheetHandle();

  Widget _journal(WorkoutViewState state) {
    final theme = UiKitTheme.of(context);
    final exercise = state.exercises.isEmpty ? null : state.exercises[state.exerciseIndex];
    final sets = exercise?.planned.workingSets ?? [];
    final extraSets = [
      for (final execution in state.workout?.executions ?? [])
        if (execution.plannedExerciseId == exercise?.planned.id)
          for (final set in execution.sets)
            if (set.plannedSetId == null && set.outcome == WorkoutSetOutcome.performed) set,
    ];
    final extraInputs = state.extraSetInputs[exercise?.planned.id] ?? const [];
    final firstSet = sets.firstOrNull;
    final weight = firstSet?.targetWeightKg;
    final reps = firstSet?.minReps ?? firstSet?.maxReps;
    final summary = weight != null
        ? '${sets.length} × $weight кг'
        : reps != null
        ? '${sets.length} × $reps повторений'
        : null;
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.exerciseName, style: theme.text.s24Line32.w700.primary),
                if (summary != null) ...[
                  const SizedBox(height: 4),
                  Text(summary, style: theme.text.s14.w400.secondary),
                ],
                const SizedBox(height: 20),
                Text('Журнал выполнения', style: theme.text.s16.w700.primary),
                const SizedBox(height: 10),
                UiKitSetLog(
                  rows: [
                    for (var i = 0; i < (sets.isEmpty ? state.totalSets : sets.length); i++) _setRow(state, i),
                    for (var i = 0; i < extraSets.length; i++)
                      UiKitSetRow(
                        key: ValueKey('extra:${extraSets[i].id}'),
                        number: sets.length + i + 1,
                        repetitions: extraSets[i].repetitions ?? 0,
                        weight: extraSets[i].weightKg?.round() ?? 0,
                        target: '—', isActive: false, isDone: true,
                        onRepetitionsChanged: (_) {}, onWeightChanged: (_) {}, onComplete: null,
                      ),
                    if (exercise != null)
                      for (var i = 0; i < extraInputs.length; i++)
                        UiKitSetRow(
                          key: ValueKey('extra-draft:${exercise.planned.id}:${extraInputs[i].id}'),
                          number: sets.length + extraSets.length + i + 1,
                          repetitions: extraInputs[i].repetitions,
                          weight: extraInputs[i].weight,
                          target: '—', isActive: true, isDone: false, isBusy: state.isBusy,
                          onRepetitionsChanged: (value) => viewModel.changeExtraSetInput(exercise.planned.id, extraInputs[i].id, repetitions: value),
                          onWeightChanged: (value) => viewModel.changeExtraSetInput(exercise.planned.id, extraInputs[i].id, weight: value),
                          onComplete: () {
                            FocusScope.of(context).unfocus();
                            viewModel.logExtraSet(exercise.planned.id, extraInputs[i].id);
                          },
                        ),
                  ],
                  onAddSet: () => viewModel.addExtraSet(state.exerciseIndex),
                ),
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
    final current = index == state.setNumber - 1 && state.phase == WorkoutPhase.set;
    final sets = state.exercises.isEmpty ? null : state.exercises[state.exerciseIndex].planned.workingSets;
    final planned = sets != null && index < sets.length ? sets[index] : null;
    final input = planned == null ? null : state.setInputs[planned.id];
    final plannedWeight = planned?.targetWeightKg;
    final minReps = planned?.minReps;
    final maxReps = planned?.maxReps;
    final targetReps = minReps != null && maxReps != null && minReps != maxReps
        ? '$minReps–$maxReps'
        : '${minReps ?? maxReps ?? ''}';
    final target = [
      if (plannedWeight != null) '$plannedWeight кг',
      if (targetReps.isNotEmpty) targetReps,
    ].join(' × ');
    return UiKitSetRow(
      key: ValueKey('${state.exerciseIndex}:$index'),
      number: index + 1,
      repetitions: input?.repetitions ?? (current ? state.repetitions : recorded?.repetitions ?? planned?.minReps ?? 0),
      weight: input?.weight ?? (current ? state.weightKg : recorded?.weightKg?.round() ?? planned?.targetWeightKg?.round() ?? 0),
      target: target.isEmpty ? '—' : target,
      isActive: !done,
      isDone: done,
      isBusy: state.isBusy,
      onRepetitionsChanged: (value) => viewModel.changeSetInput(state.exerciseIndex, index, repetitions: value),
      onWeightChanged: (value) => viewModel.changeSetInput(state.exerciseIndex, index, weight: value),
      onComplete: () {
        FocusScope.of(context).unfocus();
        viewModel.logSelectedSet(state.exerciseIndex, index);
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
                targetAnchor: Alignment.bottomRight,
                followerAnchor: Alignment.topRight,
                offset: const Offset(0, 4),
                child: Align(
                  alignment: Alignment.topRight,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      final value = Curves.easeOutCubic.transform(_animation.value);
                      return Opacity(
                        opacity: value,
                        child: Transform.scale(
                          scale: 0.94 + value * 0.06,
                          alignment: Alignment.topRight,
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
        child: Center(
          child: CompositedTransformTarget(
            link: _link,
            child: UiKitIconButton(
              iconAsset: 'assets/uikit/icon_more.svg',
              label: 'Действия с тренировкой',
              onPressed: widget.enabled ? _open : null,
              variant: UiKitIconButtonVariant.circle,
            ),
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
      segments: [
        for (var index = 0; index < completed.length; index++)
          UiKitProgressSegment(
            percent: completed[index] * 100,
            weight: counts[index] > 0 ? counts[index].toDouble() : 1,
          ),
      ],
    );
  }
}

class _RestProgressPainter extends CustomPainter {
  const _RestProgressPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const segments = 21;
    final center = Offset(size.width / 2, size.height - 8);
    final paint = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < segments; index++) {
      final angle = math.pi + math.pi * index / (segments - 1);
      final direction = Offset(math.cos(angle), math.sin(angle));
      paint.color = index < segments * progress.clamp(0.0, 1.0)
          ? UiKitColors.orange300
          : UiKitColors.gray700.withValues(alpha: 0.7);
      canvas.drawLine(center + direction * 86, center + direction * 101, paint);
    }
  }

  @override
  bool shouldRepaint(_RestProgressPainter oldDelegate) => progress != oldDelegate.progress;
}
