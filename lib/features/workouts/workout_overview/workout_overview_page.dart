import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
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
    child: stateObserver(
      builder: (context, state) {
        final workout = state.workout;
        return Scaffold(
          backgroundColor: FitColors.background,
          appBar: AppBar(
            backgroundColor: FitColors.background,
            foregroundColor: FitColors.text,
            elevation: 0,
            leading: IconButton(
              onPressed: viewModel.navigateBack,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          bottomNavigationBar: workout == null || state.isLoading
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    heightFactor: 1,
                    child: FilledButton.icon(
                      onPressed: state.isStarting
                          ? null
                          : workout.status == 'scheduled'
                          ? viewModel.start
                          : workout.status == 'in_progress'
                          ? viewModel.openActiveWorkout
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: FitColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 50),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(
                        state.isStarting
                            ? 'Начинаем…'
                            : workout.status == 'in_progress'
                            ? 'Продолжить тренировку'
                            : workout.status == 'finished'
                            ? 'Тренировка завершена'
                            : 'Начать тренировку',
                      ),
                    ),
                  ),
                ),
          body: SafeArea(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : workout == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Тренировка не загружена', style: TextStyle(color: FitColors.text)),
                        TextButton(onPressed: viewModel.load, child: const Text('Повторить')),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: viewModel.load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        Text(
                          workout.title,
                          style: const TextStyle(color: FitColors.text, fontSize: 24, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _infoChip('${state.exercises.length} ${_exerciseLabel(state.exercises.length)}'),
                            if (workout.workingSetCount > 0) _infoChip('${workout.workingSetCount} рабочих подходов'),
                          ],
                        ),
                        if (workout.notes?.isNotEmpty == true) ...[
                          const SizedBox(height: 16),
                          Text(workout.notes!, style: const TextStyle(color: FitColors.muted, fontSize: 13)),
                        ],
                        const SizedBox(height: 24),
                        _progress(workout),
                        const SizedBox(height: 28),
                        const Text(
                          'Набор упражнений',
                          style: TextStyle(color: FitColors.text, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 20),
                        if (state.exercises.isEmpty)
                          const Text('В плане пока нет упражнений', style: TextStyle(color: FitColors.muted))
                        else
                          ..._exerciseList(state.exercises),
                      ],
                    ),
                  ),
          ),
        );
      },
    ),
  );

  Widget _progress(Workout workout) {
    final plannedIds = {
      for (final exercise in workout.plan)
        for (final set in exercise.workingSets) set.id,
    };
    final performedIds = {
      for (final execution in workout.executions)
        for (final set in execution.sets)
          if (set.outcome == WorkoutSetOutcome.performed && plannedIds.contains(set.plannedSetId)) set.plannedSetId,
    };
    final progress = plannedIds.isEmpty ? 0.0 : performedIds.length / plannedIds.length;

    return StreamBuilder<int>(
      stream: workout.status == 'in_progress' ? Stream.periodic(const Duration(seconds: 1), (tick) => tick) : null,
      builder: (context, snapshot) {
        final startedAt = workout.startedAt;
        final end = workout.finishedAt ?? (workout.status == 'in_progress' ? DateTime.now() : startedAt);
        final elapsed = startedAt == null || end == null ? Duration.zero : end.difference(startedAt);
        final seconds = elapsed.isNegative ? 0 : elapsed.inSeconds;
        final time = '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$time | ${(progress * 100).round()}%', style: const TextStyle(color: FitColors.text, fontSize: 12)),
            const SizedBox(height: 4),
            Row(
              children: [
                for (var index = 0; index < 3; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        value: (progress * 3 - index).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: FitColors.surfaceSoft,
                        valueColor: const AlwaysStoppedAnimation<Color>(FitColors.primary),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _infoChip(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: FitColors.surfaceSoft, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(color: FitColors.text, fontSize: 12)),
  );

  List<Widget> _exerciseList(List<WorkoutExercise> exercises) {
    final widgets = <Widget>[];
    var index = 0;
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
        widgets.add(_superset(group));
      }
      widgets.add(const SizedBox(height: 12));
    }
    return widgets;
  }

  Widget _superset(List<WorkoutExercise> exercises) {
    final counts = exercises.map((item) => item.planned.workingSets.length).toSet();
    final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
    return Container(
      decoration: const BoxDecoration(border: Border(left: BorderSide(color: FitColors.muted, width: 2))),
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rounds == null ? 'СУПЕРСЕТ' : 'СУПЕРСЕТ · $rounds ${_roundLabel(rounds)}',
            style: const TextStyle(color: FitColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < exercises.length; i++) ...[
            _exerciseRow(exercises[i]),
            if (i < exercises.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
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

  Widget _exerciseRow(WorkoutExercise item) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () => viewModel.showExercise(item),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: FitImage(url: item.exercise.imageUrl, width: 40, height: 40),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.exercise.name, style: const TextStyle(color: FitColors.text, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(_setSummary(item.planned), style: const TextStyle(color: FitColors.muted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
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
