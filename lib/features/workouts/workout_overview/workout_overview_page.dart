import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/presentation/fit_shimmer.dart';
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
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_superset.dart';
import 'package:fitai/uikit/components/progress/ui_kit_segmented_progress.dart';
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
        return Scaffold(
          backgroundColor: const Color(0xFF040B0E),
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: _backButton(),
          ),
          bottomNavigationBar: state.isLoading
              ? const SafeArea(
                  minimum: EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: FitShimmer(child: FitShimmerBlock(height: 52, radius: 12)),
                )
              : workout == null
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: UiKitButton(
                    label: state.isStarting
                        ? 'Начинаем…'
                        : workout.status == 'in_progress'
                        ? 'Продолжить тренировку'
                        : workout.status == 'finished'
                        ? 'Тренировка завершена'
                        : 'Начать тренировку',
                    onPressed: state.isStarting
                        ? null
                        : workout.status == 'scheduled'
                        ? viewModel.start
                        : workout.status == 'in_progress'
                        ? viewModel.openActiveWorkout
                        : null,
                    trailing: const Icon(Icons.play_arrow),
                  ),
                ),
          body: SafeArea(
            top: false,
            child: state.isLoading
                ? _loadingOverview()
                : workout == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Тренировка не загружена', style: theme.text.s14.w400.primary),
                        TextButton(onPressed: viewModel.load, child: const Text('Повторить')),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: viewModel.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      children: [
                        _header(workout, state.exercises.length),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _progress(workout),
                              const SizedBox(height: 28),
                              Text('Упражнения', style: TextStyle(
                                fontFamily: 'Sora', fontSize: 20, height: 28 / 20,
                                fontWeight: FontWeight.w700, color: theme.textPrimary,
                              )),
                              if (workout.notes?.isNotEmpty == true) ...[
                                const SizedBox(height: 4),
                                Text(workout.notes!, style: theme.text.s14.w400.secondary),
                              ],
                              const SizedBox(height: 24),
                              if (state.exercises.isEmpty)
                                Text('В плане пока нет упражнений', style: theme.text.s14.w400.secondary)
                              else
                                ..._exerciseList(state.exercises),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    ),
  );

  Widget _loadingOverview() => FitShimmer(
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 54, 16, 24),
      children: [
        const FitShimmerBlock(width: double.infinity, height: 36),
        const SizedBox(height: 8),
        const Row(children: [
          FitShimmerBlock(width: 100, height: 32, radius: 100),
          SizedBox(width: 8),
          FitShimmerBlock(width: 100, height: 32, radius: 100),
        ]),
        const SizedBox(height: 94),
        const FitShimmerBlock(width: 100, height: 20),
        const SizedBox(height: 8),
        const FitShimmerBlock(height: 8),
        const SizedBox(height: 28),
        const Align(alignment: Alignment.centerLeft, child: FitShimmerBlock(width: 150, height: 28)),
        const SizedBox(height: 24),
        for (var index = 0; index < 4; index++) ...[
          const Row(
            children: [
              FitShimmerBlock(width: 60, height: 60),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FitShimmerBlock(width: 180, height: 20),
                    SizedBox(height: 8),
                    FitShimmerBlock(width: 110, height: 14),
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

  Widget _backButton() => IconButton(
    onPressed: viewModel.navigateBack,
    icon: Icon(Icons.chevron_left, color: UiKitTheme.of(context).textSecondary),
  );

  Widget _header(Workout workout, int exerciseCount) => SizedBox(
    height: MediaQuery.paddingOf(context).top + 214,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: MediaQuery.paddingOf(context).top + 17, left: 0, right: 0, height: 197,
          child: Image.asset('assets/workout/overview_header.png', fit: BoxFit.cover),
        ),
        Positioned(
          left: 0, right: 0, bottom: 0, height: 16,
          child: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xFF040B0E)],
            ),
          )),
        ),
        Positioned(
          left: 16, right: 16, top: MediaQuery.paddingOf(context).top + 54,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(workout.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(
                fontFamily: 'Sora', fontSize: 28, height: 36 / 28,
                fontWeight: FontWeight.w700, color: UiKitTheme.of(context).textPrimary,
              )),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                UiKitChip(label: '$exerciseCount ${_exerciseLabel(exerciseCount)}', variant: UiKitChipVariant.bright),
                if (workout.workingSetCount > 0)
                  UiKitChip(label: '${workout.workingSetCount} подходов', variant: UiKitChipVariant.bright),
              ]),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _progress(Workout workout) {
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
              : exercise.workingSets.where((set) => performedIds.contains(set.id)).length * 100 / exercise.workingSets.length,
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

  List<Widget> _exerciseList(List<WorkoutExercise> exercises) {
    final widgets = <Widget>[];
    var index = 0;
    var supersetNumber = 0;
    while (index < exercises.length) {
      final item = exercises[index];
      final supersetId = item.planned.supersetId;
      if (supersetId == null || supersetId.isEmpty) {
        widgets.add(_exerciseRow(item));
        index++;
      } else {
        final group = <WorkoutExercise>[];
        while (index < exercises.length && exercises[index].planned.supersetId == supersetId) {
          group.add(exercises[index++]);
        }
        widgets.add(_superset(group, ++supersetNumber));
      }
      widgets.add(const SizedBox(height: 12));
    }
    return widgets;
  }

  Widget _superset(List<WorkoutExercise> exercises, int number) {
    final counts = exercises.map((item) => item.planned.workingSets.length).toSet();
    final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
    return UiKitSuperset(
      label: rounds == null ? 'Суперсет $number' : 'Суперсет $number · $rounds ${_roundLabel(rounds)}',
      handleBuilder: (context, handle) => const SizedBox.shrink(),
      items: [
        for (final item in exercises)
          UiKitSupersetItemData(
            title: item.exercise.name,
            subtitle: _setSummary(item.planned),
            image: _exerciseImage(item),
            onTap: () => viewModel.showExercise(item),
          ),
      ],
    );
  }

  ImageProvider? _exerciseImage(WorkoutExercise item) {
    final url = item.exercise.imageUrl;
    return url == null || url.isEmpty ? null : NetworkImage(url);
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

  String _roundLabel(int count) {
    final lastTwo = count % 100;
    if (lastTwo >= 11 && lastTwo <= 14) return 'кругов';
    switch (count % 10) {
      case 1:
        return 'круг';
      case 2:
      case 3:
      case 4:
        return 'круга';
      default:
        return 'кругов';
    }
  }

  Widget _exerciseRow(WorkoutExercise item) => UiKitExerciseItem(
    title: item.exercise.name,
    subtitle: _setSummary(item.planned),
    image: _exerciseImage(item),
    onTap: () => viewModel.showExercise(item),
  );

  Future<void> _showExerciseSheet() async {
    await showModalBottomSheet<void>(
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
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: ExerciseVideo(
                      videoUrl: item.exercise.videoUrl,
                      imageUrl: item.exercise.imageUrl,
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
                        style: const TextStyle(
                          color: FitColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.timer_outlined,
                        size: 15,
                        color: FitColors.muted,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Отдых по самочувствию',
                        style: TextStyle(color: FitColors.muted, fontSize: 12),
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
                      style: const TextStyle(color: FitColors.muted),
                    ),
                  ],
                  if (item.exercise.warning?.isNotEmpty == true) ...[
                    const SizedBox(height: 12),
                    Text(
                      item.exercise.warning!,
                      style: const TextStyle(color: FitColors.accent),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          '№',
                          style: TextStyle(color: FitColors.muted),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Рекомендация',
                          style: TextStyle(color: FitColors.accent),
                        ),
                      ),
                    ],
                  ),
                  for (var index = 0; index < item.planned.workingSets.length; index++)
                    _setRow(index + 1, item.planned.workingSets[index]),
                ],
              );
            },
          ),
        ),
      ),
    );
    if (mounted) viewModel.closeExercise();
  }

  Widget _setRow(int number, PlannedSet set) => Container(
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
            style: const TextStyle(color: FitColors.muted),
          ),
        ),
        Expanded(
          child: Text(
            _setTarget(set),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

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
}
