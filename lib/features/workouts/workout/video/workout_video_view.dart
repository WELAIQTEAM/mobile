import 'package:fitai/gen/assets.gen.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/presentation/rest_duration_format.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_segmented_progress.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';

class WorkoutVideoView extends StatefulWidget {
  const WorkoutVideoView({super.key, required this.viewModel, required this.setsForExercise});

  final WorkoutViewModel viewModel;
  final ExerciseSetsViewModel Function(String) setsForExercise;

  @override
  State<WorkoutVideoView> createState() => _WorkoutVideoViewState();
}

class _WorkoutVideoViewState extends State<WorkoutVideoView> {
  double? _sheetHeight;
  double _downwardOverscroll = 0;
  late final PageController _pageController;
  WorkoutViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: viewModel.state.exerciseIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: UiKitTheme.of(context).surface,
      extendBodyBehindAppBar: true,
      appBar: UiKitAppBar(
        onBack: viewModel.showWorkoutList,
        backLabel: 'Вернуться к списку упражнений',
        actions: [
          BlocBuilder<WorkoutViewModel, WorkoutViewState>(
            bloc: viewModel,
            buildWhen: (previous, current) => previous.isBusy != current.isBusy,
            builder: (context, state) => UiKitButton(
              label: 'Завершить',
              onPressed: state.isBusy ? null : viewModel.finishFromMenu,
              size: UiKitButtonSize.compact,
              width: UiKitButtonWidth.content,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox.square(
            dimension: 32,
            child: BlocBuilder<WorkoutViewModel, WorkoutViewState>(
              bloc: viewModel,
              buildWhen: (previous, current) =>
                  previous.isBusy != current.isBusy ||
                  previous.exerciseIndex != current.exerciseIndex ||
                  !identical(previous.exercises, current.exercises),
              builder: (context, state) => UiKitIconButton(
                iconAsset: Assets.uikit.iconMore.path,
                label: 'Действия с упражнением',
                onPressed: state.isBusy || state.exercises.isEmpty
                    ? null
                    : () => viewModel.showExerciseActions(state.exerciseIndex),
                variant: UiKitIconButtonVariant.accentCircle,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<WorkoutViewModel, WorkoutViewState>(
        bloc: viewModel,
        buildWhen: (previous, current) =>
            !identical(previous.workout, current.workout) ||
            !identical(previous.exercises, current.exercises) ||
            previous.exerciseIndex != current.exerciseIndex ||
            previous.setNumber != current.setNumber ||
            previous.showsRecordedSet != current.showsRecordedSet ||
            previous.isBusy != current.isBusy ||
            previous.canRetryFinish != current.canRetryFinish ||
            previous.phase != current.phase ||
            previous.isCollapsed != current.isCollapsed ||
            previous.isExerciseListOpen != current.isExerciseListOpen,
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
                  BlocListener<WorkoutViewModel, WorkoutViewState>(
                    bloc: viewModel,
                    listenWhen: (previous, current) => previous.exerciseIndex != current.exerciseIndex,
                    listener: (context, state) {
                      if (_pageController.hasClients && _pageController.page?.round() != state.exerciseIndex) {
                        _pageController.jumpToPage(state.exerciseIndex);
                      }
                    },
                    child: PageView.builder(
                      controller: _pageController,
                      physics: state.isBusy ? const NeverScrollableScrollPhysics() : null,
                      allowImplicitScrolling: true,
                      itemCount: state.exercises.length,
                      onPageChanged: viewModel.selectExercise,
                      findChildIndexCallback: (key) {
                        if (key is! ValueKey<String>) return null;
                        final index = state.exercises.indexWhere((item) => item.planned.id == key.value);
                        return index < 0 ? null : index;
                      },
                      itemBuilder: (context, index) => ExerciseVideo(
                        key: ValueKey(state.exercises[index].planned.id),
                        videoUrl: state.exercises[index].exercise.videoUrl,
                        autoplay: true,
                        isActive: index == state.exerciseIndex,
                        isPlaying: index == state.exerciseIndex && !resting,
                        background: true,
                      ),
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
                              BlocBuilder<WorkoutViewModel, WorkoutViewState>(
                                bloc: viewModel,
                                buildWhen: (previous, current) =>
                                    previous.seconds != current.seconds || previous.restDuration != current.restDuration,
                                builder: (context, timerState) => SizedBox(
                                  width: 210,
                                  height: 120,
                                  child: CustomPaint(
                                    painter: _RestProgressPainter(timerState.restDuration == 0 ? 0 : timerState.seconds / timerState.restDuration),
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Text(
                                        _time(timerState.seconds),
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
                    child: _WorkoutProgress(state: state, viewModel: viewModel, exerciseProgress: _exerciseProgress),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: GestureDetector(
                        onVerticalDragStart: (_) =>
                            setState(() => _sheetHeight = state.isCollapsed ? collapsed : expanded),
                        onVerticalDragUpdate: (details) => setState(
                          () => _sheetHeight = ((_sheetHeight ?? collapsed) - details.delta.dy).clamp(
                            collapsed,
                            expanded,
                          ),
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
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0) return false;
        if (notification is ScrollStartNotification || notification is ScrollEndNotification) {
          _downwardOverscroll = 0;
        } else if (notification is OverscrollNotification &&
            notification.dragDetails != null &&
            notification.overscroll < 0 &&
            !viewModel.state.isCollapsed) {
          _downwardOverscroll -= notification.overscroll;
          if (_downwardOverscroll >= 40) {
            _downwardOverscroll = 0;
            viewModel.collapseSheet();
          }
        }
        return false;
      },
      child: SingleChildScrollView(
        physics: state.isCollapsed
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: state.isCollapsed ? viewModel.expandSheet : viewModel.collapseSheet,
              child: _handle(),
            ),
            AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                final page = _pageController.hasClients ? _pageController.page : null;
                final blur = page == null ? 0.0 : (page - page.round()).abs() * 16;
                return ClipRect(
                  child: ImageFiltered(
                    enabled: blur > 0,
                    imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.exerciseName, style: theme.text.s24Line32.w700.primary),
                    if (exercise != null) ...[
                      const SizedBox(height: 8),
                      Material(
                        color: theme.surfaceSelected,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: state.isBusy ? null : () => viewModel.chooseRestDuration(state.exerciseIndex),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(Assets.uikit.iconRest.path),
                                const SizedBox(width: 4),
                                Text(
                                  'Отдых: ${formatRestDuration(Duration(seconds: exercise.planned.restSeconds))}',
                                  style: theme.text.s12.w400.accent,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text('Журнал выполнения', style: theme.text.s16.w700.primary),
                    const SizedBox(height: 10),
                    if (exercise != null) ExerciseSetsView(viewModel: widget.setsForExercise(exercise.planned.id)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _exerciseList(WorkoutViewState state) {
    final theme = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(behavior: HitTestBehavior.opaque, onTap: viewModel.closeExerciseList, child: _handle()),
        Padding(
          padding: const EdgeInsets.only(left: 20, top: 14, right: 20, bottom: 8),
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

class _WorkoutProgress extends StatelessWidget {
  const _WorkoutProgress({required this.state, required this.viewModel, required this.exerciseProgress});

  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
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
    final segments = [
      for (var index = 0; index < completed.length; index++)
        UiKitProgressSegment(
          percent: completed[index] * 100,
          weight: counts[index] > 0 ? counts[index].toDouble() : 1,
        ),
    ];
    return BlocBuilder<WorkoutViewModel, WorkoutViewState>(
      bloc: viewModel,
      buildWhen: (previous, current) =>
          previous.seconds != current.seconds || previous.workout?.startedAt != current.workout?.startedAt,
      builder: (context, timerState) {
        final startedAt = timerState.workout?.startedAt;
        final seconds = startedAt == null
            ? timerState.seconds
            : DateTime.now().difference(startedAt).inSeconds.clamp(0, 9999999);
        final time = '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
        return UiKitSegmentedProgress(timeLabel: time, totalPercent: percent, segments: segments);
      },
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
