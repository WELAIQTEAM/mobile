import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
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
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/progress/ui_kit_segmented_progress.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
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
  @override
  Widget build(BuildContext context) => stateListener(
    listenWhen: (previous, current) => previous.selectedExercise == null && current.selectedExercise != null,
    listener: (context, state) => _showExerciseSheet(),
    child: stateObserver(
      builder: (context, state) {
        final workout = state.workout;
        final theme = UiKitTheme.of(context);
        final exerciseGroups = _groupExercises(state.exercises);
        return UiKitScaffold(
          backgroundColor: theme.background,
          appBar: UiKitAppBar(
            onBack: viewModel.navigateBack,
            backLabel: 'Back',
            backButton: UiKitGlassPanel(
              radius: 24,
              child: InkWell(
                onTap: viewModel.navigateBack,
                child: const SizedBox(width: 44, height: 44, child: Icon(Icons.chevron_left, color: Colors.white)),
              ),
            ),
            blur: false,
            toolbarHeight: 46,
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(40) * 1.1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    workout?.title ?? 'Workout',
                    style: theme.text.s28.w700.primary.copyWith(
                      fontFamily: 'BarlowCondensed',
                      fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                      fontWeight: FontWeight.w800,
                      fontSize: 40,
                      height: 1.1,
                    ),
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
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(color: theme.accent.withValues(alpha: .45), blurRadius: 22, spreadRadius: 1),
                      ],
                    ),
                    child: UiKitButton(
                      height: 56,
                      labelStyle: const TextStyle(
                        fontFamily: 'BarlowCondensed',
                        fontFamilyFallback: ['Sora', 'Manrope'],
                        fontWeight: FontWeight.w800,
                        fontSize: 21,
                        color: Colors.black,
                        letterSpacing: .42,
                      ),
                      borderRadius: 100,
                      label: state.isStarting
                          ? 'Starting…'
                          : workout.status == 'in_progress'
                          ? 'Continue workout'
                          : workout.status == 'finished'
                          ? 'Workout completed'
                          : 'Start workout',
                      onPressed: state.isStarting || state.isSavingOrder
                          ? null
                          : workout.status == 'scheduled'
                          ? viewModel.start
                          : workout.status == 'in_progress'
                          ? viewModel.openActiveWorkout
                          : null,
                      leading: const Icon(Icons.play_arrow),
                    ),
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
                        Text('Could not load workout', style: theme.text.s14.w400.primary),
                        TextButton(onPressed: viewModel.load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: viewModel.load,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPersistentHeader(
                        delegate: _OverviewHeader(
                          topInset: insets.top,
                          workout: workout,
                          exerciseCount: state.exercises.length,
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (workout.notes?.isNotEmpty == true) ...[
                                Text(workout.notes!, style: theme.text.s14.w400.secondary),
                                const SizedBox(height: 8),
                              ],
                              _OverviewComposition(workout: workout),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.only(left: 16, top: _OverviewHeader.contentSpacing, right: 16),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EXERCISES',
                                style: theme.text.s20.w700.primary.copyWith(
                                  fontFamily: 'BarlowCondensed',
                                  fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                                  fontWeight: FontWeight.w800,
                                  fontSize: 30,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.only(left: 16, top: 16, right: 16, bottom: 24),
                        sliver: exerciseGroups.isEmpty
                            ? SliverToBoxAdapter(
                                child: Text('No exercises in this workout yet', style: theme.text.s14.w400.secondary),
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
                                        ? UiKitGlassPanel(
                                            tint: const Color(0x66000000),
                                            borderColor: const Color(0x73FFFFFF),
                                            child: InkWell(
                                              onTap: () => viewModel.showExercise(item),
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                                child: UiKitExerciseItem(
                                                  imageSize: 56,
                                                  imageRadius: 14,
                                                  imageSpacing: 14,
                                                  titleStyle: theme.text.s16.w600.primary.copyWith(
                                                    fontSize: 15,
                                                    height: 1.25,
                                                  ),
                                                  subtitleStyle: theme.text.s13.w400.secondary.copyWith(height: 1.25),
                                                  subtitleSpacing: 3,
                                                  title: item.exercise.name,
                                                  subtitle: _setSummary(item.planned),
                                                  image: _exerciseImage(item),
                                                  trailing: state.isStarting
                                                      ? null
                                                      : _ExerciseActionsButton(
                                                          onPressed: () => viewModel.showExerciseActions(item),
                                                        ),
                                                ),
                                              ),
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
  });

  static const double extraHeight = 92;
  static const double contentSpacing = 28;

  final double topInset;
  final Workout workout;
  final int exerciseCount;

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
                _OverviewChip(label: '$exerciseCount ${_exerciseLabel(exerciseCount)}'),
                if (workout.workingSetCount > 0)
                  _OverviewChip(label: '${workout.workingSetCount} ${workout.workingSetCount == 1 ? 'set' : 'sets'}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _OverviewHeader oldDelegate) =>
      topInset != oldDelegate.topInset || workout != oldDelegate.workout || exerciseCount != oldDelegate.exerciseCount;
}

class _OverviewChip extends StatelessWidget {
  const _OverviewChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => UiKitGlassPanel(
    radius: 100,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    child: Text(label, style: UiKitTheme.of(context).text.s12.w600.primary),
  );
}

class _OverviewComposition extends StatelessWidget {
  const _OverviewComposition({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final count = workout.plan.length;
    return UiKitGlassPanel(
      radius: 24,
      tint: const Color(0x66000000),
      borderColor: const Color(0x80FFFFFF),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('01', style: theme.text.s10.w600.secondary.copyWith(letterSpacing: .4, height: 1.2)),
          const SizedBox(height: 8),
          if (count > 0)
            LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) SizedBox(width: math.min(3.0, constraints.maxWidth / (count * 2))),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0x29FFFFFF),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            Container(
              height: 6,
              decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(3)),
            ),
          const SizedBox(height: 8),
          Text(
            'WORKOUT',
            style: theme.text.s20.w700.primary.copyWith(
              fontFamily: 'BarlowCondensed',
              fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
              fontWeight: FontWeight.w800,
              fontSize: 18,
              height: 1.1,
              letterSpacing: .18,
            ),
          ),
          Text('$count ${_exerciseLabel(count)}', style: theme.text.s10.w400.secondary.copyWith(fontSize: 11)),
          if (workout.status == 'in_progress' || workout.status == 'finished') ...[
            const SizedBox(height: 16),
            _OverviewProgress(workout: workout),
          ],
        ],
      ),
    );
  }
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
    final theme = UiKitTheme.of(context);
    final label = rounds == null
        ? 'Superset $number'
        : 'Superset $number · $rounds ${rounds == 1 ? 'round' : 'rounds'}';
    final swapIcon = Icon(Icons.repeat, size: 18, color: theme.accent);
    return UiKitGlassPanel(
      tint: const Color(0x66000000),
      borderColor: const Color(0x73FFFFFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, top: 12, right: 14, bottom: 4),
            child: Row(
              children: [
                if (onSwap == null || exercises.length < 2)
                  swapIcon
                else if (exercises.length == 2)
                  InkWell(
                    onTap: () => onSwap!(0),
                    child: Semantics(button: true, label: 'Swap exercises', child: swapIcon),
                  )
                else
                  PopupMenuButton<int>(
                    tooltip: 'Swap exercises',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onSelected: onSwap,
                    itemBuilder: (context) => [
                      for (var i = 0; i < exercises.length - 1; i++)
                        PopupMenuItem(
                          value: i,
                          child: Text('${exercises[i].exercise.name} ↔ ${exercises[i + 1].exercise.name}'),
                        ),
                    ],
                    child: swapIcon,
                  ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    style: theme.text.s10.w600.accent.copyWith(fontSize: 11, letterSpacing: .88, height: 1.2),
                  ),
                ),
              ],
            ),
          ),
          for (var index = 0; index < exercises.length; index++) ...[
            if (index > 0) const Divider(height: 1, thickness: 1, color: Color(0x14FFFFFF)),
            InkWell(
              onTap: () => onTap(exercises[index]),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: UiKitExerciseItem(
                  imageSize: 56,
                  imageRadius: 14,
                  imageSpacing: 14,
                  titleStyle: theme.text.s16.w600.primary.copyWith(fontSize: 15, height: 1.25),
                  subtitleStyle: theme.text.s13.w400.secondary.copyWith(height: 1.25),
                  subtitleSpacing: 3,
                  title: exercises[index].exercise.name,
                  subtitle: _setSummary(exercises[index].planned),
                  image: _exerciseImage(exercises[index]),
                  trailing: onActions == null
                      ? null
                      : _ExerciseActionsButton(onPressed: () => onActions!(exercises[index])),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExerciseActionsButton extends StatelessWidget {
  const _ExerciseActionsButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Exercise actions',
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    icon: Icon(Icons.more_horiz, size: 20, color: UiKitTheme.of(context).textSecondary),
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

String _exerciseLabel(int count) => count == 1 ? 'exercise' : 'exercises';

String _setSummary(PlannedExercise item) {
  final working = item.workingSets;
  if (working.isEmpty) return 'No sets planned';
  return '${working.length} ${working.length == 1 ? 'set' : 'sets'} · ${_setTarget(working.first)}';
}

String _setTarget(PlannedSet set) {
  final parts = <String>[];
  if (set.targetWeightKg != null) parts.add('${set.targetWeightKg} kg');
  if (set.minReps != null) {
    final range = set.maxReps == null || set.maxReps == set.minReps
        ? '${set.minReps}'
        : '${set.minReps}–${set.maxReps}';
    parts.add('$range reps');
  }
  if (set.targetDurationSec != null) parts.add('${set.targetDurationSec} sec');
  if (set.targetDistanceM != null) parts.add('${set.targetDistanceM} m');
  return parts.isEmpty ? 'As comfortable' : parts.join(' · ');
}
