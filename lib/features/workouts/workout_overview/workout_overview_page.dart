import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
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
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Ваша тренировка'),
        leading: IconButton(
          onPressed: viewModel.navigateBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: stateObserver(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            final workout = state.workout;
            if (workout == null)
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Тренировка не загружена'),
                    TextButton(
                      onPressed: viewModel.load,
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            return RefreshIndicator(
              onRefresh: viewModel.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                children: [
                  Text(
                    'ПЛАН · ${_dateLabel(workout)}',
                    style: const TextStyle(
                      color: FitColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    workout.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (workout.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    Text(
                      workout.notes!,
                      style: const TextStyle(color: FitColors.muted),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FitCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: _metric(
                            '${state.exercises.length}',
                            'упражнения',
                          ),
                        ),
                        Expanded(
                          child: _metric(
                            '${workout.workingSetCount}',
                            'рабочих подходов',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Text(
                        'Рабочие',
                        style: TextStyle(color: FitColors.muted, fontSize: 13),
                      ),
                      const Spacer(),
                      Text(
                        '${state.exercises.length} по плану',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final item in state.exercises) ...[
                    _exerciseCard(item),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  const FitCard(
                    child: Row(
                      children: [
                        Icon(Icons.self_improvement, color: FitColors.accent),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Разминка · отдельно',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Суставная подготовка и лёгкие разминочные подходы.',
                                style: TextStyle(
                                  color: FitColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: state.isStarting
                        ? null
                        : workout.status == 'scheduled'
                        ? viewModel.start
                        : workout.status == 'in_progress'
                        ? viewModel.openActiveWorkout
                        : null,
                    child: Text(
                      state.isStarting
                          ? 'Начинаем…'
                          : workout.status == 'in_progress'
                          ? 'Продолжить тренировку'
                          : workout.status == 'finished'
                          ? 'Тренировка завершена'
                          : 'Начать тренировку',
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _metric(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 11, color: FitColors.muted)),
    ],
  );

  Widget _exerciseCard(WorkoutExercise item) => Material(
    color: FitColors.surfaceSoft,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: FitColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => viewModel.showExercise(item),
      child: Row(
        children: [
          FitImage(url: item.exercise.imageUrl, width: 72, height: 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.exercise.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _setSummary(item.planned),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: FitColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.more_horiz, color: FitColors.muted),
          ),
        ],
      ),
    ),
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
                    child: Stack(
                      children: [
                        FitImage(
                          url: item.exercise.imageUrl,
                          width: double.infinity,
                          height: 220,
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Chip(
                            label: Text(
                              item.exercise.videoUrl == null ? 'Техника упражнения' : 'Видео техники',
                            ),
                            backgroundColor: FitColors.background,
                          ),
                        ),
                        if (item.exercise.videoUrl != null)
                          Positioned.fill(
                            child: Center(
                              child: IconButton.filled(
                                onPressed: state.isOpeningVideo ? null : viewModel.openExerciseVideo,
                                icon: state.isOpeningVideo
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.play_arrow, size: 32),
                              ),
                            ),
                          ),
                      ],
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

  String _dateLabel(Workout workout) {
    final date = workout.scheduledDate;
    if (date == null) return 'БЕЗ ДАТЫ';
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}
