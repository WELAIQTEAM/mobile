import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/features/workouts/presentation/superset_label.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_image_strip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_superset.dart';
import 'package:fitai/uikit/components/progress/ui_kit_segmented_progress.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutOverviewPage extends StatefulWidget with HasInitialParams {
  const WorkoutOverviewPage({super.key, required this.initialParams});

  @override
  final WorkoutOverviewInitialParams initialParams;

  @override
  State<WorkoutOverviewPage> createState() => _WorkoutOverviewPageState();
}

class _WorkoutOverviewPageState extends State<WorkoutOverviewPage>
    with ViewModelStateMixinAuto<WorkoutOverviewViewState, WorkoutOverviewViewModel, WorkoutOverviewPage> {
  late final ScrollController _scrollController;
  final _progressKey = GlobalKey();
  bool _showToolbarBlur = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      onAttach: (_) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateToolbarBlur();
      }),
    )..addListener(_updateToolbarBlur);
  }

  void _updateToolbarBlur() {
    final progressBox = _progressKey.currentContext?.findRenderObject();
    final progressHeight = progressBox is RenderBox && progressBox.hasSize ? progressBox.size.height : 28.0;
    final blurOffset = math.max(0.0, _OverviewHeader.extraHeight - progressHeight);
    final showBlur = _scrollController.hasClients && _scrollController.offset >= blurOffset;
    if (showBlur != _showToolbarBlur) setState(() => _showToolbarBlur = showBlur);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateToolbarBlur);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => stateListener(
    listenWhen: (previous, current) => previous.selectedExercise == null && current.selectedExercise != null,
    listener: (context, state) => _showExerciseSheet(),
    child: stateObserver(
      builder: (context, state) {
        final workout = state.workout;
        final theme = UiKitTheme.of(context);
        final muscleImages = workout == null ? <ImageProvider>[] : workoutMuscleImages(workout);
        final exerciseGroups = _groupExercises(state.exercises);
        return UiKitScaffold(
          backgroundColor: theme.background,
          appBar: UiKitAppBar(
            onBack: viewModel.navigateBack,
            blur: _showToolbarBlur && workout != null && !state.isLoading,
            toolbarHeight: 46,
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(28) * 36 / 28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    workout?.title ?? 'Тренировка',
                    style: theme.text.s28.w700.primary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: state.isLoading
              ? const SafeArea(
                  minimum: EdgeInsets.only(left: 16, top: 12, right: 16, bottom: 16),
                  child: UiKitShimmer(child: UiKitShimmerBlock(height: 48, radius: 20)),
                )
              : workout == null
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.only(left: 16, top: 12, right: 16, bottom: 16),
                  child: UiKitButton(
                    label: state.isStarting
                        ? 'Начинаем…'
                        : workout.status == 'in_progress'
                        ? 'Продолжить тренировку'
                        : workout.status == 'finished'
                        ? 'Тренировка завершена'
                        : 'Начать тренировку',
                    onPressed: state.isStarting || state.isSavingOrder
                        ? null
                        : workout.status == 'scheduled'
                        ? viewModel.start
                        : workout.status == 'in_progress'
                        ? viewModel.openActiveWorkout
                        : null,
                    trailing: const Icon(Icons.play_arrow),
                  ),
                ),
          bodyBuilder: (context, insets) => state.isLoading
              ? _OverviewLoading(topInset: insets.top)
              : workout == null
              ? Padding(
                  padding: insets,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Тренировка не загружена', style: theme.text.s14.w400.primary),
                        TextButton(onPressed: viewModel.load, child: const Text('Повторить')),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: viewModel.load,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPersistentHeader(
                        delegate: _OverviewHeader(
                          topInset: insets.top,
                          workout: workout,
                          exerciseCount: state.exercises.length,
                          progressKey: _progressKey,
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.only(left: 16, top: _OverviewHeader.contentSpacing, right: 16),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Упражнения', style: theme.text.s20.w700.primary),
                              if (workout.notes?.isNotEmpty == true) ...[
                                const SizedBox(height: 4),
                                Text(workout.notes!, style: theme.text.s14.w400.secondary),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (muscleImages.isNotEmpty)
                        SliverPadding(
                          padding: EdgeInsets.only(top: workout.notes?.isNotEmpty == true ? 8 : 24),
                          sliver: SliverToBoxAdapter(
                            child: UiKitImageStrip(
                              images: muscleImages,
                              height: 56,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                          ),
                        ),
                      SliverPadding(
                        padding: const EdgeInsets.only(left: 16, top: 32, right: 16, bottom: 24),
                        sliver: exerciseGroups.isEmpty
                            ? SliverToBoxAdapter(
                                child: Text('В плане пока нет упражнений', style: theme.text.s14.w400.secondary),
                              )
                            : SliverList.builder(
                                itemCount: exerciseGroups.length,
                                itemBuilder: (context, index) {
                                  final group = exerciseGroups[index];
                                  final item = group.exercises.first;
                                  return Padding(
                                    key: ValueKey(
                                      group.number == null
                                          ? 'exercise:${item.planned.id}'
                                          : 'superset:${item.planned.supersetId}',
                                    ),
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: group.number == null
                                        ? UiKitExerciseItem(
                                            title: item.exercise.name,
                                            subtitle: _setSummary(item.planned),
                                            image: _exerciseImage(item),
                                            onTap: () => viewModel.showExercise(item),
                                            trailing: state.isStarting
                                                ? null
                                                : _ExerciseActionsButton(
                                                    onPressed: () => viewModel.showExerciseActions(item),
                                                  ),
                                          )
                                        : _OverviewSuperset(
                                            exercises: group.exercises,
                                            number: group.number!,
                                            onTap: viewModel.showExercise,
                                            onSwap: workout.status == 'finished' || state.isStarting
                                                ? null
                                                : (itemIndex) => viewModel.swapSupersetExercises(
                                                    item.planned.supersetId!,
                                                    itemIndex,
                                                  ),
                                            onActions: state.isStarting ? null : viewModel.showExerciseActions,
                                          ),
                                  );
                                },
                              ),
                      ),
                      SliverLayoutBuilder(
                        builder: (context, constraints) => SliverToBoxAdapter(
                          child: SizedBox(
                            height: math.max(
                              0.0,
                              constraints.viewportMainAxisExtent +
                                  _OverviewHeader.extraHeight +
                                  _OverviewHeader.contentSpacing -
                                  constraints.precedingScrollExtent,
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
  );

  Future<void> _showExerciseSheet() async {
    await showUiKitModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: FitColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: 0.76,
          child: stateObserver(
            builder: (context, state) {
              final item = state.selectedExercise;
              if (item == null) return const SizedBox.shrink();
              final theme = UiKitTheme.of(context);
              return ListView(
                padding: const EdgeInsets.only(left: 20, top: 4, right: 20, bottom: 24),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: ExerciseVideo(
                      videoUrl: item.exercise.videoUrl,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.exercise.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${item.planned.workingSets.length} рабочих подхода',
                        style: theme.text.s13.w400.secondary,
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.timer_outlined,
                        size: 15,
                        color: FitColors.muted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Отдых по самочувствию',
                        style: theme.text.s12.w400.secondary,
                      ),
                    ],
                  ),
                  if (item.exercise.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Text(item.exercise.description!),
                  ],
                  if (item.exercise.instructionText?.isNotEmpty == true) ...[
                    const SizedBox(height: 12),
                    Text(
                      item.exercise.instructionText!,
                      style: theme.text.s14.w400.secondary,
                    ),
                  ],
                  if (item.exercise.warning?.isNotEmpty == true) ...[
                    const SizedBox(height: 12),
                    Text(
                      item.exercise.warning!,
                      style: theme.text.s14.w400.accent,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          '№',
                          style: theme.text.s14.w400.secondary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Рекомендация',
                          style: theme.text.s14.w400.accent,
                        ),
                      ),
                    ],
                  ),
                  for (var index = 0; index < item.planned.workingSets.length; index++)
                    _ExerciseSetRow(number: index + 1, set: item.planned.workingSets[index]),
                ],
              );
            },
          ),
        ),
      ),
    );
    if (mounted) viewModel.closeExercise();
  }
}

class _OverviewLoading extends StatelessWidget {
  const _OverviewLoading({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) => UiKitShimmer(
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(left: 16, top: topInset + 16, right: 16, bottom: 24),
      children: [
        const UiKitShimmerBlock(width: double.infinity, height: 36),
        const SizedBox(height: 8),
        const Row(
          children: [
            UiKitShimmerBlock(width: 100, height: 32, radius: 100),
            SizedBox(width: 8),
            UiKitShimmerBlock(width: 100, height: 32, radius: 100),
          ],
        ),
        const SizedBox(height: 94),
        const UiKitShimmerBlock(width: 100, height: 20),
        const SizedBox(height: 8),
        const UiKitShimmerBlock(height: 8),
        const SizedBox(height: 28),
        const Align(alignment: Alignment.centerLeft, child: UiKitShimmerBlock(width: 150, height: 28)),
        const SizedBox(height: 24),
        for (var index = 0; index < 4; index++) ...[
          const Row(
            children: [
              UiKitShimmerBlock(width: 60, height: 60),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UiKitShimmerBlock(width: 180, height: 20),
                    SizedBox(height: 8),
                    UiKitShimmerBlock(width: 110, height: 14),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    ),
  );
}

class _OverviewHeader extends SliverPersistentHeaderDelegate {
  _OverviewHeader({
    required this.topInset,
    required this.workout,
    required this.exerciseCount,
    required this.progressKey,
  });

  static const double extraHeight = 184;
  static const double contentSpacing = 28;

  final double topInset;
  final Workout workout;
  final int exerciseCount;
  final GlobalKey progressKey;

  @override
  double get minExtent => 0;

  @override
  double get maxExtent => topInset + extraHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = UiKitTheme.of(context);
    final imageOpacity = 1 - (shrinkOffset / extraHeight).clamp(0.0, 1.0);
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: imageOpacity,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: constraints.maxWidth * 406 / 393,
                      child: Assets.workout.overviewFigma.image(fit: BoxFit.cover),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, theme.background],
                            stops: const [0.55, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: topInset + 4,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                UiKitChip(label: '$exerciseCount ${_exerciseLabel(exerciseCount)}', variant: UiKitChipVariant.dark),
                if (workout.workingSetCount > 0)
                  UiKitChip(label: '${workout.workingSetCount} подходов', variant: UiKitChipVariant.dark),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: _OverviewProgress(key: progressKey, workout: workout),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _OverviewHeader oldDelegate) =>
      topInset != oldDelegate.topInset || workout != oldDelegate.workout || exerciseCount != oldDelegate.exerciseCount;
}

class _OverviewProgress extends StatelessWidget {
  const _OverviewProgress({super.key, required this.workout});
  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final exercises = [...workout.plan]..sort((a, b) => a.position.compareTo(b.position));
    final plannedIds = {
      for (final exercise in exercises)
        for (final set in exercise.workingSets) set.id,
    };
    final performedIds = {
      for (final execution in workout.executions)
        for (final set in execution.sets)
          if (set.outcome == WorkoutSetOutcome.performed && plannedIds.contains(set.plannedSetId)) set.plannedSetId,
    };
    final percent = plannedIds.isEmpty ? 0 : (performedIds.length * 100 / plannedIds.length).round();
    final segments = [
      for (final exercise in exercises)
        UiKitProgressSegment(
          percent: exercise.workingSets.isEmpty
              ? 0
              : exercise.workingSets.where((set) => performedIds.contains(set.id)).length *
                    100 /
                    exercise.workingSets.length,
        ),
    ];
    return StreamBuilder<int>(
      stream: workout.status == 'in_progress' ? Stream.periodic(const Duration(seconds: 1), (tick) => tick) : null,
      builder: (context, snapshot) {
        final startedAt = workout.startedAt;
        final end = workout.finishedAt ?? (workout.status == 'in_progress' ? DateTime.now() : startedAt);
        final elapsed = startedAt == null || end == null ? Duration.zero : end.difference(startedAt);
        final seconds = elapsed.isNegative ? 0 : elapsed.inSeconds;
        final time = '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
        return UiKitSegmentedProgress(
          timeLabel: time,
          totalPercent: percent,
          segments: segments,
        );
      },
    );
  }
}

List<({List<WorkoutExercise> exercises, int? number})> _groupExercises(List<WorkoutExercise> exercises) {
  final groups = <({List<WorkoutExercise> exercises, int? number})>[];
  var index = 0;
  var supersetNumber = 0;
  while (index < exercises.length) {
    final item = exercises[index];
    final supersetId = item.planned.supersetId;
    if (supersetId == null || supersetId.isEmpty) {
      groups.add((exercises: [item], number: null));
      index++;
    } else {
      final group = <WorkoutExercise>[];
      while (index < exercises.length && exercises[index].planned.supersetId == supersetId) {
        group.add(exercises[index++]);
      }
      groups.add((exercises: group, number: ++supersetNumber));
    }
  }
  return groups;
}

class _OverviewSuperset extends StatelessWidget {
  const _OverviewSuperset({
    super.key,
    required this.exercises,
    required this.number,
    required this.onTap,
    this.onSwap,
    this.onActions,
  });

  final List<WorkoutExercise> exercises;
  final int number;
  final ValueChanged<WorkoutExercise> onTap;
  final ValueChanged<int>? onSwap;
  final ValueChanged<WorkoutExercise>? onActions;

  @override
  Widget build(BuildContext context) {
    final counts = exercises.map((item) => item.planned.workingSets.length).toSet();
    final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
    return UiKitSuperset(
      label: rounds == null ? 'Суперсет $number' : 'Суперсет $number · $rounds ${supersetRoundLabel(rounds)}',
      handleBuilder: (context, handle) => const SizedBox.shrink(),
      onSwap: onSwap,
      items: [
        for (final item in exercises)
          UiKitSupersetItemData(
            id: item.planned.id,
            title: item.exercise.name,
            subtitle: _setSummary(item.planned),
            image: _exerciseImage(item),
            onTap: () => onTap(item),
            trailing: onActions == null ? null : _ExerciseActionsButton(onPressed: () => onActions!(item)),
          ),
      ],
    );
  }
}

class _ExerciseActionsButton extends StatelessWidget {
  const _ExerciseActionsButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => UiKitIconButton(
    iconAsset: Assets.uikit.iconMore.path,
    label: 'Действия с упражнением',
    onPressed: onPressed,
    variant: UiKitIconButtonVariant.plain,
  );
}

class _ExerciseSetRow extends StatelessWidget {
  const _ExerciseSetRow({required this.number, required this.set});
  final int number;
  final PlannedSet set;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: FitColors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$number',
              style: theme.text.s14.w400.secondary,
            ),
          ),
          Expanded(
            child: Text(
              _setTarget(set),
              style: theme.text.s14.w600.primary,
            ),
          ),
        ],
      ),
    );
  }
}

ImageProvider? _exerciseImage(WorkoutExercise item) {
  final url = item.exercise.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}

String _exerciseLabel(int count) {
  final lastTwo = count % 100;
  if (lastTwo >= 11 && lastTwo <= 14) return 'упражнений';
  switch (count % 10) {
    case 1:
      return 'упражнение';
    case 2:
    case 3:
    case 4:
      return 'упражнения';
    default:
      return 'упражнений';
  }
}

String _setSummary(PlannedExercise item) {
  final working = item.workingSets;
  if (working.isEmpty) return 'План пока пуст';
  return '${working.length} подхода · ${_setTarget(working.first)}';
}

String _setTarget(PlannedSet set) {
  final parts = <String>[];
  if (set.targetWeightKg != null) parts.add('${set.targetWeightKg} кг');
  if (set.minReps != null) {
    final range = set.maxReps == null || set.maxReps == set.minReps
        ? '${set.minReps}'
        : '${set.minReps}–${set.maxReps}';
    parts.add('$range повт.');
  }
  if (set.targetDurationSec != null) parts.add('${set.targetDurationSec} сек');
  if (set.targetDistanceM != null) parts.add('${set.targetDistanceM} м');
  return parts.isEmpty ? 'По самочувствию' : parts.join(' · ');
}
