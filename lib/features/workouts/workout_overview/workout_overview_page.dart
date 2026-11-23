import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_layout.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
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
  @override
  Widget build(BuildContext context) => stateListener(
    listenWhen: (previous, current) => previous.selectedExercise == null && current.selectedExercise != null,
    listener: (context, state) => _showExerciseSheet(),
    child: stateObserver(
      builder: (context, state) {
        final workout = state.workout;
        final theme = UiKitTheme.of(context);
        if (state.isLoading || workout == null) {
          return UiKitScaffold(
            appBar: UiKitAppBar(onBack: viewModel.navigateBack, backLabel: 'Back'),
            bodyBuilder: (context, insets) => state.isLoading
                ? _OverviewLoading(topInset: insets.top)
                : Padding(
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
                  ),
          );
        }
        final date = workout.scheduledDate;
        final duration = workout.duration?.inMinutes;
        final busy = state.isStarting || state.isSavingOrder || state.isAdding;
        return WorkoutOverviewLayout(
          title: workout.title,
          eyebrow: date == null ? 'Workout' : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1],
          chips: [
            if (duration != null && duration > 0) '$duration min',
            '${state.exercises.length} ${_exerciseLabel(state.exercises.length)}',
            if (workout.workingSetCount > 0)
              '${workout.workingSetCount} ${workout.workingSetCount == 1 ? 'set' : 'sets'}',
          ],
          description: workout.notes,
          stages: _stages(state),
          startLabel: state.isStarting
              ? 'Starting…'
              : switch (workout.status) {
                  'in_progress' => 'Continue workout',
                  'finished' => 'Workout completed',
                  _ => 'Start workout',
                },
          onStart: busy
              ? null
              : switch (workout.status) {
                  'scheduled' => viewModel.start,
                  'in_progress' => viewModel.openActiveWorkout,
                  _ => null,
                },
          onAdd: busy || workout.status == 'finished' ? null : viewModel.addExercise,
          onBack: viewModel.navigateBack,
          onRefresh: viewModel.load,
        );
      },
    ),
  );

  List<OverviewStage> _stages(WorkoutOverviewViewState state) {
    final completion = state.workout?.exerciseCompletion ?? const <String, double>{};
    final sections = <({String title, List<Widget> cards, List<WorkoutExercise> exercises})>[];
    for (final group in groupWorkoutExercises(state.exercises)) {
      final title = group.section;
      if (sections.isEmpty || sections.last.title != title) sections.add((title: title, cards: [], exercises: []));
      final section = sections.last;
      final item = group.exercises.first;
      final onActions = state.isStarting ? null : viewModel.showExerciseActions;
      section.exercises.addAll(group.exercises);
      section.cards.add(
        group.number == null
            ? UiKitExerciseCard(
                key: ValueKey(item.planned.id),
                row: _exerciseRow(item, onTap: viewModel.showExercise, onActions: onActions),
              )
            : _OverviewSuperset(
                key: ValueKey(item.planned.supersetId),
                exercises: group.exercises,
                number: group.number!,
                onTap: viewModel.showExercise,
                onActions: onActions,
                onSwap: state.workout?.status == 'finished' || state.isStarting
                    ? null
                    : (index) => viewModel.swapSupersetExercises(item.planned.supersetId!, index),
              ),
      );
    }
    return [
      for (final section in sections)
        OverviewStage(
          title: section.title,
          sectionTitle: section.title == 'Main' ? 'Main workout' : section.title,
          summary: '${section.exercises.length} ${_exerciseLabel(section.exercises.length)}',
          exerciseProgress: [for (final exercise in section.exercises) completion[exercise.planned.id] ?? 0],
          cards: section.cards,
        ),
    ];
  }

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
    final label = rounds == null
        ? 'Superset $number'
        : 'Superset $number · $rounds ${rounds == 1 ? 'round' : 'rounds'}';
    return UiKitOverviewSuperset(
      label: label,
      rows: [
        for (var index = 0; index < exercises.length; index++)
          _exerciseRow(
            exercises[index],
            badge: '${supersetLetter(number)}${index + 1}',
            onTap: onTap,
            onActions: onActions,
          ),
      ],
      onSwap: onSwap,
    );
  }
}

UiKitOverviewExerciseRow _exerciseRow(
  WorkoutExercise exercise, {
  String? badge,
  required ValueChanged<WorkoutExercise> onTap,
  required ValueChanged<WorkoutExercise>? onActions,
}) => UiKitOverviewExerciseRow(
  title: exercise.exercise.name,
  subtitle: _setSummary(exercise.planned),
  image: _exerciseImage(exercise),
  badge: badge,
  onTap: () => onTap(exercise),
  onActions: onActions == null ? null : () => onActions(exercise),
);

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
  final working = item.workingSets.isEmpty ? item.sets : item.workingSets;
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
