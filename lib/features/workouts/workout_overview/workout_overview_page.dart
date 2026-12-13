import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_layout.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/presentation/planned_set_format.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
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
  Widget build(BuildContext context) => stateObserver(
    buildWhen: (a, b) =>
        a.workout != b.workout ||
        a.exercises != b.exercises ||
        a.isLoading != b.isLoading ||
        a.isStarting != b.isStarting,
    builder: (context, state) {
      final workout = state.workout;
      final theme = UiKitTheme.of(context);
      if (state.isLoading || workout == null) {
        return UiKitScaffold(
          appBar: workoutOverviewAppBar(context, viewModel.navigateBack),
          bodyBuilder: (context, insets) => state.isLoading
              ? const SizedBox.shrink()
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
      return WorkoutOverviewLayout(
        title: workout.title,
        eyebrow: date == null ? 'Workout' : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1],
        chips: [
          if (duration != null && duration > 0) '$duration min',
          '${state.exercises.length} ${_exerciseLabel(state.exercises.length)}',
          if (workout.plan.any((exercise) => exercise.sets.any((set) => (set.targetWeightKg ?? 0) > 0)))
            'With equipment'
          else if (workout.workingSetCount > 0)
            '${workout.workingSetCount} ${workout.workingSetCount == 1 ? 'set' : 'sets'}',
        ],
        description: workout.notes,
        stages: _stages(state),
        startButton: stateObserver(
          buildWhen: (a, b) =>
              a.isStarting != b.isStarting ||
              a.isSavingOrder != b.isSavingOrder ||
              a.isAdding != b.isAdding ||
              a.workout?.status != b.workout?.status,
          builder: (_, actionState) {
            final busy = actionState.isStarting || actionState.isAdding || actionState.isSavingOrder;
            final active = actionState.workout?.status == 'in_progress';
            return OverviewStartButton(
              label: actionState.isStarting
                  ? 'Starting…'
                  : active
                  ? 'Continue workout'
                  : 'Start workout',
              onPressed: busy
                  ? null
                  : switch (actionState.workout?.status) {
                      'template' => viewModel.start,
                      'in_progress' => viewModel.openActiveWorkout,
                      _ => null,
                    },
            );
          },
        ),
        onBack: viewModel.navigateBack,
        onRefresh: viewModel.load,
      );
    },
  );

  List<OverviewStage> _stages(WorkoutOverviewViewState state) {
    return [
      for (final section in state.sections)
        OverviewStage(
          title: section.title,
          sectionTitle: section.title == 'Main' ? 'Main workout' : section.title,
          exerciseCount: section.exerciseCount,
          summary: section.plannedDuration,
          cards: [for (final group in section.groups) _exerciseCard(group, state.isStarting)],
        ),
    ];
  }

  Widget _exerciseCard(WorkoutExerciseGroup group, bool actionsDisabled) {
    final item = group.exercises.first;
    void onOpen(WorkoutExercise exercise) => viewModel.openExercise(exercise, group);
    void onActions(WorkoutExercise exercise) => viewModel.showExerciseActions(exercise, supersetNumber: group.number);
    return group.number == null
        ? UiKitExerciseCard(
            key: ValueKey(item.planned.id),
            row: _exerciseRow(item, onOpen: onOpen, onActions: onActions, actionsEnabled: !actionsDisabled),
          )
        : _OverviewSuperset(
            key: ValueKey(item.planned.supersetId),
            exercises: group.exercises,
            number: group.number!,
            actionsEnabled: !actionsDisabled,
            onOpen: onOpen,
            onActions: onActions,
            onSwap: actionsDisabled
                ? null
                : (index) => viewModel.swapSupersetExercises(item.planned.supersetId!, index),
          );
  }
}

class _OverviewSuperset extends StatelessWidget {
  const _OverviewSuperset({
    super.key,
    required this.exercises,
    required this.number,
    this.onSwap,
    required this.onOpen,
    required this.onActions,
    required this.actionsEnabled,
  });

  final List<WorkoutExercise> exercises;
  final int number;
  final ValueChanged<int>? onSwap;
  final ValueChanged<WorkoutExercise> onActions, onOpen;
  final bool actionsEnabled;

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
            roundsShown: rounds != null,
            actionsEnabled: actionsEnabled,
            onOpen: onOpen,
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
  bool roundsShown = false,
  required ValueChanged<WorkoutExercise> onOpen,
  required ValueChanged<WorkoutExercise> onActions,
  required bool actionsEnabled,
}) => UiKitOverviewExerciseRow(
  title: exercise.exercise.name,
  subtitle: overviewSetSummary(exercise.planned, roundsShown: roundsShown),
  image: _exerciseImage(exercise),
  badge: badge,
  actionsEnabled: actionsEnabled,
  onOpen: actionsEnabled ? () => onOpen(exercise) : null,
  onActions: () => onActions(exercise),
);

ImageProvider? _exerciseImage(WorkoutExercise item) {
  final url = item.exercise.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}

String _exerciseLabel(int count) => count == 1 ? 'exercise' : 'exercises';
